import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_app/core/services/command_runner.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/core/services/trace_service.dart';
import 'package:network_app/core/services/export_service.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/core/widgets/recent_probes_card.dart';
import 'package:network_app/database/drift_database.dart';

void main() {
  test('ping parser distinguishes reachability and execution failures', () {
    expect(
      PingService.parseResult(
        0,
        '64 bytes from 127.0.0.1: icmp_seq=0 ttl=64 time=1.25 ms',
      ).latencyMs,
      1.25,
    );
    expect(
      PingService.parseResult(
        0,
        'Reply from 127.0.0.1: bytes=32 time<1ms TTL=128',
      ).isReachable,
      true,
    );
    expect(
      PingService.parseResult(0, 'Destination host unreachable.').isReachable,
      false,
    );
    expect(
      PingService.parseResult(2, '', 'Operation not permitted').error,
      isNotNull,
    );
    expect(
      PingService.parseResult(0, 'unexpected locale output').error,
      isNotNull,
    );
  });
  test('trace TTL arguments are platform and address-family specific', () {
    expect(TraceService.probeArguments('127.0.0.1', 4, macOS: false), [
      '-c',
      '1',
      '-t',
      '4',
      '-W',
      '2',
      '127.0.0.1',
    ]);
    expect(TraceService.probeArguments('127.0.0.1', 4, macOS: true), [
      '-c',
      '1',
      '-m',
      '4',
      '-W',
      '2000',
      '127.0.0.1',
    ]);
    expect(TraceService.probeArguments('::1', 4, macOS: true), [
      '-c',
      '1',
      '-h',
      '4',
      '::1',
    ]);
  });
  test('deadline kills the process and resolves promptly', () async {
    final clock = Stopwatch()..start();
    await expectLater(
      CommandRunner().run('/bin/sleep', [
        '30',
      ], timeout: const Duration(milliseconds: 100)),
      throwsA(isA<TimeoutException>()),
    );
    expect(clock.elapsed.inSeconds, lessThan(3));
  }, skip: Platform.isWindows);
  test('cancelling a silent stream kills its child process', () async {
    final child = Completer<int>();
    final subscription = CommandRunner()
        .stream('/bin/sh', ['-c', r'echo $$; exec sleep 30'])
        .listen((chunk) {
          if (!child.isCompleted) child.complete(int.parse(chunk.trim()));
        });
    final pid = await child.future.timeout(const Duration(seconds: 3));
    await subscription.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final exists = await Process.run('/bin/kill', ['-0', '$pid']);
    expect(exists.exitCode, isNot(0));
  }, skip: Platform.isWindows);
  test('CSV quotes fields and guards spreadsheet formulas', () {
    expect(ExportService.cell('a,"b"'), '"a,""b"""');
    expect(ExportService.cell('=1+1'), '"\'=1+1"');
    expect(ExportService.cell('نص'), '"نص"');
  });
  test('diagnostics exclude raw errors and target data', () {
    final data = ExportService.diagnostics(
      const MonitorHealth(
        running: true,
        active: 1,
        queued: 2,
        total: 3,
        completed: 4,
        errors: 5,
        lastError: 'secret host 192.0.2.1',
      ),
    );
    expect(data.toString(), isNot(contains('192.0.2.1')));
    expect(data.containsKey('lastError'), false);
  });
  test(
    'probe statistics count failures and do not bridge outages for jitter',
    () {
      final now = DateTime.now();
      final samples = [
        PingLog(
          id: 1,
          linkId: 1,
          status: 'online',
          timestamp: now,
          latency: 10,
        ),
        PingLog(
          id: 2,
          linkId: 1,
          status: 'online',
          timestamp: now,
          latency: 14,
        ),
        PingLog(id: 3, linkId: 1, status: 'offline', timestamp: now),
        PingLog(
          id: 4,
          linkId: 1,
          status: 'online',
          timestamp: now,
          latency: 40,
        ),
      ];
      final stats = ProbeStatistics(samples);
      expect(stats.failureRate, 25);
      expect(stats.jitter, 4);
      expect(stats.maximum, 40);
    },
  );
}

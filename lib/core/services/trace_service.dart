import 'dart:async';
import 'dart:io';
import 'package:network_app/core/services/command_runner.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/core/utils/ip_validator.dart';

class TraceService {
  static const int maxHops = 15;
  final _runner = CommandRunner();

  static List<String> probeArguments(
    String host,
    int ttl, {
    required bool macOS,
  }) => [
    '-c',
    '1',
    macOS ? (host.contains(':') ? '-h' : '-m') : '-t',
    '$ttl',
    if (!(macOS && host.contains(':'))) ...['-W', macOS ? '2000' : '2'],
    host,
  ];

  Stream<String> traceStream(String host) {
    if (!IpValidator.isValid(host)) {
      return Stream.error(ArgumentError('Invalid IP address'));
    }
    late StreamController<String> controller;
    var cancelled = false;
    StreamSubscription<String>? windows;
    final buffer = StringBuffer('Trace to $host ($maxHops hops max)\n\n');
    void emit() {
      if (!cancelled) controller.add(buffer.toString());
    }

    Future<void> run() async {
      try {
        emit();
        if (Platform.isWindows) {
          windows = _runner
              .stream('tracert', [
                '-d',
                '-h',
                '$maxHops',
                '-w',
                '2000',
                host,
              ], timeout: const Duration(seconds: 90))
              .listen(
                (chunk) {
                  buffer.write(chunk);
                  emit();
                },
                onError: (Object e) {
                  if (!cancelled) controller.addError(e);
                },
                onDone: () {
                  if (!cancelled) unawaited(controller.close());
                },
              );
          return;
        }
        final stopwatch = Stopwatch()..start();
        for (
          var ttl = 1;
          ttl <= maxHops && !cancelled && stopwatch.elapsed.inSeconds < 90;
          ttl++
        ) {
          try {
            final result = await _runner.run(
              PingService.executableFor(host),
              probeArguments(host, ttl, macOS: Platform.isMacOS),
              timeout: const Duration(seconds: 4),
            );
            if (cancelled) return;
            final output = '${result.stdout}${result.stderr}';
            final reply = RegExp(
              r'(?:from|From)\s+(.+?)(?::\s|\s+icmp_seq)',
            ).firstMatch(output)?.group(1);
            final reached =
                result.exitCode == 0 &&
                RegExp(r'time[=<]').hasMatch(output) &&
                !output.toLowerCase().contains('exceeded');
            buffer.writeln('$ttl  ${reply ?? '*'}');
            if (reached) {
              buffer.writeln('\nTrace complete.');
              emit();
              return;
            }
          } on TimeoutException {
            buffer.writeln('$ttl  *');
          }
          emit();
        }
        buffer.writeln('\nTrace stopped at $maxHops hops.');
        emit();
      } catch (e, stack) {
        if (!cancelled) controller.addError(e, stack);
      } finally {
        if (!Platform.isWindows && !cancelled) await controller.close();
      }
    }

    controller = StreamController<String>(
      onListen: () => unawaited(run()),
      onCancel: () async {
        cancelled = true;
        _runner.cancelAll();
        await windows?.cancel();
      },
    );
    return controller.stream;
  }
}

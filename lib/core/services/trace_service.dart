import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Network path diagnostics using ping TTL probes (macOS/Linux) or tracert (Windows).
class TraceService {
  static const int _maxHops = 15;
  static const Duration _timeout = Duration(seconds: 90);

  String get _pingExecutable {
    if (Platform.isMacOS) return '/sbin/ping';
    if (Platform.isLinux) return '/bin/ping';
    return 'ping';
  }

  /// Streams trace output as it is produced.
  Stream<String> traceStream(String host) async* {
    if (Platform.isWindows) {
      yield* _traceViaTracert(host);
    } else {
      yield* _traceViaPing(host);
    }
  }

  /// ICMP TTL probe trace — works where `traceroute` is blocked by macOS.
  Stream<String> _traceViaPing(String host) async* {
    final buffer = StringBuffer()
      ..writeln('Trace to $host ($_maxHops hops max)')
      ..writeln('Method: ICMP ping (TTL probe)')
      ..writeln('Command: $_pingExecutable -c 1 -m <ttl> $host')
      ..writeln();
    yield buffer.toString();

    for (var ttl = 1; ttl <= _maxHops; ttl++) {
      try {
        final result = await Process.run(
          _pingExecutable,
          ['-c', '1', '-m', '$ttl', '-W', '2', host],
        );
        final output = '${result.stdout}${result.stderr}';
        final hop = _parsePingHop(output, host, result.exitCode);

        if (hop.reachedDestination) {
          buffer.writeln(
            hop.latencyMs != null
                ? ' $ttl  ${hop.address}  ${hop.latencyMs!.toStringAsFixed(1)} ms'
                : ' $ttl  ${hop.address}',
          );
          buffer.writeln('\nTrace complete.');
          yield buffer.toString();
          return;
        }

        if (hop.address != null) {
          buffer.writeln(
            hop.latencyMs != null
                ? ' $ttl  ${hop.address}  ${hop.latencyMs!.toStringAsFixed(1)} ms'
                : ' $ttl  ${hop.address}',
          );
        } else {
          buffer.writeln(' $ttl  *');
        }
      } catch (e) {
        buffer.writeln(' $ttl  *  ($e)');
      }

      yield buffer.toString();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    buffer.writeln('\nTrace stopped at $_maxHops hops.');
    yield buffer.toString();
  }

  _PingHop _parsePingHop(String output, String host, int exitCode) {
    final lower = output.toLowerCase();

    if (lower.contains('time to live exceeded')) {
      final match = RegExp(
        r'from ([^\s:]+):.*time to live exceeded',
        caseSensitive: false,
      ).firstMatch(output);
      return _PingHop(address: match?.group(1));
    }

    final reply = RegExp(
      r'from ([^\s:]+):.*?(?:time[=<])([\d.]+)\s*ms',
      caseSensitive: false,
    ).firstMatch(output);

    if (reply != null) {
      final address = reply.group(1)!;
      final latency = double.tryParse(reply.group(2)!);
      final reached = exitCode == 0 &&
          !lower.contains('time to live exceeded') &&
          (address == host || lower.contains('bytes from $host'));
      return _PingHop(
        address: address,
        latencyMs: latency,
        reachedDestination: reached,
      );
    }

    return const _PingHop();
  }

  /// Windows tracert fallback.
  Stream<String> _traceViaTracert(String host) async* {
    const executable = 'tracert';
    final args = ['-d', '-h', '$_maxHops', '-w', '2000', host];
    final buffer = StringBuffer('Running: $executable ${args.join(' ')}\n\n');
    yield buffer.toString();

    late final Process process;
    try {
      process = await Process.start(executable, args, runInShell: true);
    } catch (e) {
      buffer
        ..writeln('Failed to start tracert.')
        ..writeln('Error: $e');
      yield buffer.toString();
      return;
    }

    final done = Completer<void>();
    Timer? killTimer;

    void append(String chunk) {
      if (chunk.isEmpty) return;
      buffer.write(chunk);
    }

    final stdoutSub = process.stdout
        .transform(utf8.decoder)
        .listen(append, onError: (Object e) => append('stdout error: $e\n'));
    final stderrSub = process.stderr
        .transform(utf8.decoder)
        .listen(append, onError: (Object e) => append('stderr error: $e\n'));

    killTimer = Timer(_timeout, () {
      append('\n\nTrace timed out after ${_timeout.inSeconds}s.');
      process.kill();
      if (!done.isCompleted) done.complete();
    });

    process.exitCode.then((code) {
      killTimer?.cancel();
      if (code != 0) append('\n\nExit code: $code');
      if (!done.isCompleted) done.complete();
    });

    while (!done.isCompleted) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      yield buffer.toString();
    }

    await stdoutSub.cancel();
    await stderrSub.cancel();
    yield buffer.toString();
  }
}

class _PingHop {
  const _PingHop({
    this.address,
    this.latencyMs,
    this.reachedDestination = false,
  });

  final String? address;
  final double? latencyMs;
  final bool reachedDestination;
}

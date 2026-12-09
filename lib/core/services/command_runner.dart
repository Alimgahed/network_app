import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Owns child processes, drains both pipes, and always terminates on cancel.
class CommandRunner {
  final _processes = <Process>{};
  int _generation = 0;
  void cancelAll() {
    _generation++;
    for (final process in _processes.toList()) {
      process.kill(ProcessSignal.sigkill);
    }
  }

  Future<ProcessResult> run(
    String executable,
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final generation = _generation;
    final process = await Process.start(
      executable,
      arguments,
      environment: {'LC_ALL': 'C', 'LANG': 'C'},
    );
    _processes.add(process);
    final stdout = process.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    final stderr = process.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    try {
      if (generation != _generation) throw StateError('Command cancelled');
      final exit = await process.exitCode.timeout(timeout);
      return ProcessResult(process.pid, exit, await stdout, await stderr);
    } finally {
      process.kill(ProcessSignal.sigkill);
      _processes.remove(process);
      await Future.wait([stdout, stderr]);
    }
  }

  Stream<String> stream(
    String executable,
    List<String> arguments, {
    Duration timeout = const Duration(minutes: 10),
  }) {
    late StreamController<String> controller;
    Process? process;
    Timer? timer;
    var cancelled = false;
    final subscriptions = <StreamSubscription<String>>[];
    Future<void> start() async {
      try {
        final child = await Process.start(
          executable,
          arguments,
          environment: {'LC_ALL': 'C', 'LANG': 'C'},
        );
        process = child;
        if (cancelled) {
          child.kill(ProcessSignal.sigkill);
          return;
        }
        _processes.add(child);
        final done = <Future<void>>[];
        for (final pipe in [child.stdout, child.stderr]) {
          final drained = Completer<void>();
          subscriptions.add(
            pipe
                .transform(const Utf8Decoder(allowMalformed: true))
                .listen(
                  (chunk) {
                    if (!cancelled) controller.add(chunk);
                  },
                  onError: (Object e) {
                    if (!cancelled) controller.addError(e);
                  },
                  onDone: () => drained.complete(),
                ),
          );
          done.add(drained.future);
        }
        timer = Timer(timeout, () {
          if (!cancelled) {
            controller.addError(TimeoutException('Command timed out', timeout));
          }
          child.kill(ProcessSignal.sigkill);
        });
        final code = await child.exitCode;
        if (!cancelled) {
          await Future.wait(done);
          if (code != 0) controller.add('Exit code: $code\n');
        }
      } catch (e, stack) {
        if (!cancelled) controller.addError(e, stack);
      } finally {
        timer?.cancel();
        if (process != null) {
          process!.kill(ProcessSignal.sigkill);
          _processes.remove(process);
        }
        if (!cancelled) await controller.close();
      }
    }

    controller = StreamController<String>(
      onListen: () => unawaited(start()),
      onCancel: () async {
        cancelled = true;
        timer?.cancel();
        process?.kill(ProcessSignal.sigkill);
        await Future.wait(subscriptions.map((s) => s.cancel()));
      },
    );
    return controller.stream;
  }
}

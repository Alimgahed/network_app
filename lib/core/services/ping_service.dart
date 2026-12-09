import 'dart:async';
import 'dart:io';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/services/command_runner.dart';
import 'package:network_app/core/utils/ip_validator.dart';

class PingResult {
  const PingResult({required this.isReachable, this.latencyMs, this.error});
  final bool isReachable;
  final double? latencyMs;

  /// Execution errors are distinct from a negative reachability result.
  final String? error;
}

class PingService {
  final CommandRunner _runner = CommandRunner();
  void cancelAll() => _runner.cancelAll();
  static String executableFor(String host) => Platform.isMacOS
      ? (host.contains(':') ? '/sbin/ping6' : '/sbin/ping')
      : 'ping';

  Future<PingResult> ping(String host) async {
    if (!IpValidator.isValid(host)) {
      return const PingResult(isReachable: false, error: 'Invalid IP address');
    }
    try {
      final args = Platform.isWindows
          ? ['-n', '1', '-w', '${AppConstants.pingTimeoutSeconds * 1000}', host]
          : [
              '-c',
              '1',
              if (!(Platform.isMacOS && host.contains(':'))) ...[
                '-W',
                '${Platform.isMacOS ? AppConstants.pingTimeoutSeconds * 1000 : AppConstants.pingTimeoutSeconds}',
              ],
              host,
            ];
      final result = await _runner.run(
        executableFor(host),
        args,
        timeout: const Duration(seconds: AppConstants.pingTimeoutSeconds + 2),
      );
      return parseResult(
        result.exitCode,
        '${result.stdout}',
        '${result.stderr}',
      );
    } on TimeoutException {
      return const PingResult(isReachable: false);
    } catch (e) {
      return PingResult(isReachable: false, error: 'Unable to run ping: $e');
    }
  }

  static PingResult parseResult(
    int exitCode,
    String output, [
    String stderr = '',
  ]) {
    final text = '$output\n$stderr'.toLowerCase();
    if (text.contains('permission denied') ||
        text.contains('operation not permitted') ||
        text.contains('invalid option')) {
      return PingResult(
        isReachable: false,
        error: stderr.isEmpty ? output : stderr,
      );
    }
    if (text.contains('unreachable') ||
        text.contains('timed out') ||
        text.contains('100% packet loss') ||
        text.contains('100.0% packet loss') ||
        exitCode == 1 ||
        exitCode == 2 && text.contains('timeout')) {
      return const PingResult(isReachable: false);
    }
    if (exitCode != 0) {
      return PingResult(
        isReachable: false,
        error: 'Ping exited with $exitCode: $stderr',
      );
    }
    final match =
        RegExp(
          r'(?:time|temps|zeit|tempo|время)\s*[=<]\s*(\d+(?:[.,]\d+)?)\s*ms',
          caseSensitive: false,
        ).firstMatch(output) ??
        RegExp(
          r'Average\s*=\s*(\d+(?:\.\d+)?)\s*ms',
          caseSensitive: false,
        ).firstMatch(output);
    if (match == null) {
      return const PingResult(
        isReachable: false,
        error: 'Unrecognized ping output',
      );
    }
    return PingResult(
      isReachable: true,
      latencyMs: double.tryParse(match.group(1)!.replaceAll(',', '.')),
    );
  }

  Stream<String> pingStream(String host) {
    if (!IpValidator.isValid(host)) {
      return Stream.error(ArgumentError('Invalid IP address'));
    }
    return _runner.stream(executableFor(host), [
      if (Platform.isWindows) '-t',
      host,
    ]);
  }
}

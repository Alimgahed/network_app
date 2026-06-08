import 'dart:io';

import 'package:network_app/core/constants/app_constants.dart';

/// Result of a single ICMP ping attempt.
class PingResult {
  const PingResult({
    required this.isReachable,
    this.latencyMs,
  });

  final bool isReachable;
  final double? latencyMs;
}

/// Executes system ping commands for network reachability checks.
class PingService {
  /// Pings [host] and returns reachability with round-trip latency in ms.
  Future<PingResult> ping(String host) async {
    try {
      if (Platform.isWindows) {
        return _pingWindows(host);
      } else if (Platform.isMacOS || Platform.isLinux) {
        return _pingUnix(host);
      }
      return const PingResult(isReachable: false);
    } catch (_) {
      return const PingResult(isReachable: false);
    }
  }

  Future<PingResult> _pingUnix(String host) async {
    final timeout = Platform.isMacOS 
        ? AppConstants.pingTimeoutSeconds * 1000 
        : AppConstants.pingTimeoutSeconds;

    final result = await Process.run(
      'ping',
      ['-c', '1', '-W', '$timeout', host],
    );
    if (result.exitCode != 0) {
      return const PingResult(isReachable: false);
    }
    final output = result.stdout.toString();
    final match = RegExp(r'time[=<](\d+\.?\d*)\s*ms').firstMatch(output);
    if (match != null) {
      return PingResult(
        isReachable: true,
        latencyMs: double.tryParse(match.group(1)!),
      );
    }
    return const PingResult(isReachable: true, latencyMs: 0);
  }

  Future<PingResult> _pingWindows(String host) async {
    final result = await Process.run(
      'ping',
      ['-n', '1', '-w', '${AppConstants.pingTimeoutSeconds * 1000}', host],
    );
    if (result.exitCode != 0) {
      return const PingResult(isReachable: false);
    }
    final output = result.stdout.toString();
    final match = RegExp(r'Average = (\d+)ms').firstMatch(output) ??
        RegExp(r'time[=<](\d+)ms').firstMatch(output);
    if (match != null) {
      return PingResult(
        isReachable: true,
        latencyMs: double.tryParse(match.group(1)!),
      );
    }
    return const PingResult(isReachable: true, latencyMs: 0);
  }
}

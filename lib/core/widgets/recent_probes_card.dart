import 'dart:math' as math;
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/di/injection_container.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/l10n/app_localizations.dart';

final recentProbesProvider = StreamProvider.autoDispose
    .family<List<PingLog>, int>((ref, id) {
      final db = sl<AppDatabase>();
      return (db.select(db.pingLogs)
            ..where((p) => p.linkId.equals(id))
            ..orderBy([
              (p) => OrderingTerm.desc(p.timestamp),
              (p) => OrderingTerm.desc(p.id),
            ])
            ..limit(120))
          .watch();
    });

class ProbeStatistics {
  ProbeStatistics(List<PingLog> samples) {
    final measured = samples.where((s) => s.status != 'unknown').toList();
    failureRate = measured.isEmpty
        ? double.nan
        : 100 *
              measured.where((s) => s.status == 'offline').length /
              measured.length;
    final latencies = measured
        .where((s) => s.status != 'offline' && s.latency != null)
        .map((s) => s.latency!)
        .toList();
    minimum = latencies.isEmpty ? null : latencies.reduce(math.min);
    maximum = latencies.isEmpty ? null : latencies.reduce(math.max);
    final changes = <double>[];
    for (var i = 1; i < samples.length; i++) {
      final a = samples[i - 1], b = samples[i];
      if (a.latency != null &&
          b.latency != null &&
          a.status != 'offline' &&
          b.status != 'offline') {
        changes.add((a.latency! - b.latency!).abs());
      }
    }
    jitter = changes.isEmpty
        ? null
        : changes.reduce((a, b) => a + b) / changes.length;
  }
  late final double failureRate;
  late final double? minimum, maximum, jitter;
}

class RecentProbesCard extends ConsumerWidget {
  const RecentProbesCard({super.key, required this.linkId});
  final int linkId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.recentProbes,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ref
                .watch(recentProbesProvider(linkId))
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => TextButton(
                    onPressed: () =>
                        ref.invalidate(recentProbesProvider(linkId)),
                    child: Text(l10n.error),
                  ),
                  data: (samples) {
                    if (samples.isEmpty) return Text(l10n.never);
                    final stats = ProbeStatistics(samples);
                    final chronological = samples.reversed.toList();
                    final locale = Localizations.localeOf(context).languageCode;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            Text(
                              '${l10n.packetLoss}: ${DateFormatter.formatUptime(stats.failureRate)}',
                            ),
                            Text(
                              '${l10n.jitter}: ${stats.jitter?.toStringAsFixed(1) ?? '—'} ${l10n.ms}',
                            ),
                            Text(
                              '${l10n.latencyRange}: ${stats.minimum?.toStringAsFixed(1) ?? '—'} – ${stats.maximum?.toStringAsFixed(1) ?? '—'} ${l10n.ms}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${(stats.maximum ?? 0).toStringAsFixed(1)} ${l10n.ms}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        SizedBox(
                          height: 140,
                          child: Semantics(
                            label: l10n.recentProbes,
                            child: CustomPaint(
                              painter: _LatencyPainter(
                                chronological,
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                        const Text('0 ms'),
                        Wrap(
                          textDirection: TextDirection.ltr,
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 16,
                          children: [
                            Text(
                              key: const ValueKey('probe-axis-start'),
                              textDirection: TextDirection.ltr,
                              DateFormatter.formatDateTime(
                                chronological.first.timestamp,
                                locale: locale,
                              ),
                            ),
                            Text(
                              key: const ValueKey('probe-axis-end'),
                              textDirection: TextDirection.ltr,
                              DateFormatter.formatDateTime(
                                chronological.last.timestamp,
                                locale: locale,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${l10n.online}: ●   ${l10n.offline}: ×',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }
}

class _LatencyPainter extends CustomPainter {
  _LatencyPainter(this.samples, this.color, this.error);
  final List<PingLog> samples;
  final Color color, error;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFE0E7EF)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final maxValue = samples.fold<double>(
      1,
      (m, p) => math.max(m, p.latency ?? 0),
    );
    final start = samples.first.timestamp.millisecondsSinceEpoch;
    final span = math.max(
      1,
      samples.last.timestamp.millisecondsSinceEpoch - start,
    );
    final line = Paint()
      ..color = color
      ..strokeWidth = 2;
    final failed = Paint()
      ..color = error
      ..strokeWidth = 2;
    Offset? previous;
    for (final sample in samples) {
      final x =
          (sample.timestamp.millisecondsSinceEpoch - start) / span * size.width;
      if (sample.latency == null ||
          sample.status == 'offline' ||
          sample.status == 'unknown') {
        previous = null;
        if (sample.status == 'offline') {
          canvas.drawLine(
            Offset(x - 3, size.height - 6),
            Offset(x + 3, size.height),
            failed,
          );
          canvas.drawLine(
            Offset(x + 3, size.height - 6),
            Offset(x - 3, size.height),
            failed,
          );
        }
      } else {
        final point = Offset(
          x,
          (1 - sample.latency! / maxValue) * (size.height - 8) + 4,
        );
        if (previous != null) canvas.drawLine(previous, point, line);
        canvas.drawCircle(point, 2, line);
        previous = point;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LatencyPainter old) =>
      old.samples != samples || old.color != color || old.error != error;
}

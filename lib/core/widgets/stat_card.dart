import 'package:flutter/material.dart';
import 'package:network_app/core/widgets/surface_waves.dart';
import 'package:network_app/core/theme/app_colors.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.subtitle,
    this.waves = false,
    this.compact = false,
  });
  final bool waves, compact;
  final String title, value;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  @override
  Widget build(BuildContext context) => Card(
    color: waves ? Color.lerp(Colors.white, accentColor, .035) : null,
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: waves ? SurfaceWaves(accentColor) : null,
      child: Container(
        decoration: waves
            ? null
            : BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topEnd,
                  end: AlignmentDirectional.bottomStart,
                  colors: [Colors.white, accentColor.withValues(alpha: .07)],
                ),
              ),
        padding: EdgeInsets.all(compact ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accentColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 4 : 16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: Theme.of(context).textTheme.labelSmall),
            ],
          ],
        ),
      ),
    ),
  );
}

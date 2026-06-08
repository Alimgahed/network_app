import 'package:flutter/material.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/theme/app_colors.dart';

/// Colored status dot with optional label.
class StatusIndicator extends StatelessWidget {
  const StatusIndicator({
    super.key,
    required this.status,
    this.showLabel = false,
    this.label,
    this.size = 10,
  });

  final LinkStatus status;
  final bool showLabel;
  final String? label;
  final double size;

  Color get _color => switch (status) {
        LinkStatus.online => AppColors.success,
        LinkStatus.offline => AppColors.error,
        LinkStatus.highLatency => AppColors.warning,
        LinkStatus.unknown => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: _color.withValues(alpha: 0.5),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        if (showLabel && label != null) ...[
          const SizedBox(width: 8),
          Text(
            label!,
            style: TextStyle(
              color: _color,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

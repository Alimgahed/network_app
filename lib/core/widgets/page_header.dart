import 'package:flutter/material.dart';
import 'package:network_app/core/theme/app_colors.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.icon,
    this.transparent = false,
    this.compact = false,
  });
  final IconData? icon;
  final bool transparent, compact;
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: compact ? 12 : 24),
    decoration: BoxDecoration(
      color: transparent ? Colors.transparent : AppColors.surface,
      border: transparent
          ? null
          : const Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: LayoutBuilder(
      builder: (context, c) {
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.primary, size: 30),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        );
        if (c.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              if (actions?.isNotEmpty ?? false) ...[
                const SizedBox(height: 16),
                Wrap(spacing: 8, runSpacing: 8, children: actions!),
              ],
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: heading),
            if (actions != null) ...[
              const SizedBox(width: 20),
              Wrap(spacing: 8, children: actions!),
            ],
          ],
        );
      },
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/l10n/app_localizations.dart';

class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    decoration: const BoxDecoration(
      color: Color(0xFFEAF5FF),
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.networkWorkspace,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 16),
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_rounded, color: AppColors.primary, size: 30),
              SizedBox(width: 8),
              Text(
                'Network App',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

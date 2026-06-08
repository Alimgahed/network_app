import 'package:flutter/material.dart';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/widgets/app_sidebar.dart';

/// Main application shell with fixed sidebar and content area.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          const AppSidebar(),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.contentMaxWidth,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

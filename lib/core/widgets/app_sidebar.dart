import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/routes/app_routes.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Fixed sidebar navigation for desktop layout.
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final location = GoRouterState.of(context).uri.toString();

    return Container(
      width: AppConstants.sidebarWidth,
      decoration: const BoxDecoration(
        color: AppColors.sidebar,
        border: Border(
          right: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.hub_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'NOC Monitor',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),
          _NavItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            label: l10n.dashboard,
            isSelected: location == AppRoutes.dashboard || location == '/',
            onTap: () => context.go(AppRoutes.dashboard),
          ),
          _NavItem(
            icon: Icons.link_outlined,
            selectedIcon: Icons.link,
            label: l10n.links,
            isSelected: location.startsWith(AppRoutes.links),
            onTap: () => context.go(AppRoutes.links),
          ),
          _NavItem(
            icon: Icons.timeline_outlined,
            selectedIcon: Icons.timeline,
            label: l10n.events,
            isSelected: location.startsWith(AppRoutes.events),
            onTap: () => context.go(AppRoutes.events),
          ),
          const Spacer(),
          _NavItem(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
            label: l10n.settings,
            isSelected: location.startsWith(AppRoutes.settings),
            onTap: () => context.go(AppRoutes.settings),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSelected
        ? AppColors.primary.withValues(alpha: 0.15)
        : _hovered
            ? AppColors.hover.withValues(alpha: 0.5)
            : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: AppConstants.animationDuration,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: widget.isSelected
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                : null,
          ),
          child: ListTile(
            dense: true,
            leading: Icon(
              widget.isSelected ? widget.selectedIcon : widget.icon,
              color: widget.isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            title: Text(
              widget.label,
              style: TextStyle(
                color: widget.isSelected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
            onTap: widget.onTap,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/core/widgets/empty_state.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/core/widgets/page_header.dart';
import 'package:network_app/core/widgets/skeleton_loader.dart';
import 'package:network_app/core/widgets/status_indicator.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_trace_dialog.dart';
import 'package:network_app/l10n/app_localizations.dart';

enum _LinkSortField { name, site }

/// Link monitoring table screen.
class LinksScreen extends ConsumerStatefulWidget {
  const LinksScreen({super.key});

  @override
  ConsumerState<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends ConsumerState<LinksScreen> {
  final _searchController = TextEditingController();
  final _checkingLinkIds = <int>{};
  String _searchQuery = '';
  LinkStatus? _statusFilter;
  _LinkSortField _sortField = _LinkSortField.name;
  bool _sortAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _statusLabel(LinkStatus status, AppLocalizations l10n) => switch (status) {
        LinkStatus.online => l10n.online,
        LinkStatus.offline => l10n.offline,
        LinkStatus.highLatency => l10n.highLatency,
        LinkStatus.unknown => '—',
      };

  List<LinkEntity> _filterAndSort(List<LinkEntity> links) {
    var result = links.where((link) {
      if (_statusFilter != null && link.currentStatus != _statusFilter) {
        return false;
      }
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return link.name.toLowerCase().contains(q) ||
          link.ipAddress.toLowerCase().contains(q) ||
          link.site.toLowerCase().contains(q);
    }).toList();

    result.sort((a, b) {
      int cmp;
      switch (_sortField) {
        case _LinkSortField.name:
          cmp = a.name.compareTo(b.name);
        case _LinkSortField.site:
          cmp = a.site.compareTo(b.site);
      }
      return _sortAscending ? cmp : -cmp;
    });
    return result;
  }

  Future<void> _showAddDialog() async {
    await showDialog<bool>(
      context: context,
      builder: (_) => const LinkFormDialog(),
    );
  }

  Future<void> _showEditDialog(LinkEntity link) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => LinkFormDialog(link: link),
    );
  }

  Future<void> _showTraceDialog(LinkEntity link) async {
    await showDialog<void>(
      context: context,
      builder: (_) => LinkTraceDialog(
        linkName: link.name,
        ipAddress: link.ipAddress,
      ),
    );
  }

  Future<void> _checkNow(LinkEntity link) async {
    if (_checkingLinkIds.contains(link.id)) return;
    setState(() => _checkingLinkIds.add(link.id));
    try {
      await ref.read(pingMonitorProvider).checkNow(link.id);
    } finally {
      if (mounted) {
        setState(() => _checkingLinkIds.remove(link.id));
      }
    }
  }

  Widget _actionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    Color? color,
    bool loading = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: loading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color ?? AppColors.primary,
                ),
              )
            : Icon(icon, size: 18, color: color),
        tooltip: tooltip,
        onPressed: onPressed,
        padding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        visualDensity: VisualDensity.standard,
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(LinkEntity link) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteLink),
        content: Text(l10n.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(deleteLinkUseCaseProvider).call(link.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final linksAsync = ref.watch(linksStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: l10n.links,
          actions: [
            FilledButton.icon(
              onPressed: _showAddDialog,
              icon: const Icon(Icons.add),
              label: Text(l10n.addLink),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              DropdownButton<LinkStatus?>(
                value: _statusFilter,
                hint: Text(l10n.filterByStatus),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.all)),
                  ...LinkStatus.values
                      .where((s) => s != LinkStatus.unknown)
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(_statusLabel(s, l10n)),
                        ),
                      ),
                ],
                onChanged: (v) => setState(() => _statusFilter = v),
              ),
              const SizedBox(width: AppSpacing.md),
              PopupMenuButton<_LinkSortField>(
                tooltip: l10n.sortBy,
                onSelected: (field) {
                  setState(() {
                    if (_sortField == field) {
                      _sortAscending = !_sortAscending;
                    } else {
                      _sortField = field;
                      _sortAscending = true;
                    }
                  });
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: _LinkSortField.name, child: Text(l10n.linkName)),
                  PopupMenuItem(value: _LinkSortField.site, child: Text(l10n.site)),
                ],
                child: Chip(
                  avatar: Icon(
                    _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                  ),
                  label: Text(l10n.sortBy),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: linksAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: SkeletonLoader(height: 400, borderRadius: 12),
            ),
            error: (e, _) => ErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(linksStreamProvider),
            ),
            data: (links) {
              final filtered = _filterAndSort(links);
              if (links.isEmpty) {
                return EmptyState(
                  icon: Icons.link_off,
                  title: l10n.noLinks,
                  description: l10n.noLinksDescription,
                  action: FilledButton.icon(
                    onPressed: _showAddDialog,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addLink),
                  ),
                );
              }
              if (filtered.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  title: l10n.noResults,
                  description: l10n.clearFilters,
                );
              }
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: MediaQuery.of(context).size.width - AppSpacing.lg * 3,
                      ),
                      child: DataTable(
                        showCheckboxColumn: false,
                        headingRowColor: WidgetStateProperty.all(AppColors.surfaceLight),
                        columnSpacing: AppSpacing.md,
                        horizontalMargin: AppSpacing.md,
                        columns: [
                          DataColumn(label: Text(l10n.status)),
                          DataColumn(label: Text(l10n.site)),
                          DataColumn(label: Text(l10n.actions)),
                        ],
                        rows: filtered.map((link) {
                          return DataRow(
                            cells: [
                              DataCell(StatusIndicator(
                                status: link.currentStatus,
                                showLabel: true,
                                label: _statusLabel(link.currentStatus, l10n),
                              )),
                              DataCell(
                                Text(
                                  link.site,
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _actionButton(
                                      icon: Icons.visibility_outlined,
                                      tooltip: l10n.viewDetails,
                                      onPressed: () => context.go('/links/${link.id}'),
                                    ),
                                    _actionButton(
                                      icon: Icons.network_ping,
                                      tooltip: l10n.checkNow,
                                      loading: _checkingLinkIds.contains(link.id),
                                      onPressed: _checkingLinkIds.contains(link.id)
                                          ? null
                                          : () => _checkNow(link),
                                    ),
                                    _actionButton(
                                      icon: Icons.route_outlined,
                                      tooltip: l10n.trace,
                                      onPressed: () => _showTraceDialog(link),
                                    ),
                                    _actionButton(
                                      icon: Icons.edit_outlined,
                                      tooltip: l10n.edit,
                                      onPressed: () => _showEditDialog(link),
                                    ),
                                    _actionButton(
                                      icon: Icons.delete_outline,
                                      tooltip: l10n.delete,
                                      color: AppColors.error,
                                      onPressed: () => _confirmDelete(link),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

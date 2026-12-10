import 'package:flutter/material.dart';
import 'package:network_app/features/links/presentation/widgets/link_overview_card.dart';
import 'package:network_app/core/widgets/workspace_header.dart';
import 'package:network_app/core/widgets/stat_card.dart';
import 'package:network_app/core/widgets/link_status_badge.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/services/export_service.dart';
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
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_ping_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_trace_dialog.dart';
import 'package:network_app/l10n/app_localizations.dart';
import 'package:network_app/core/services/email_service.dart';
import 'package:network_app/features/links/presentation/widgets/link_report_preview_dialog.dart';

enum _LinkSortField { name, site }

/// Link monitoring table screen.
class LinksScreen extends ConsumerStatefulWidget {
  const LinksScreen({super.key});

  @override
  ConsumerState<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends ConsumerState<LinksScreen> {
  final _searchController = TextEditingController();
  bool _filtersVisible = true;
  bool _gridView = true;
  final _checkingLinkIds = <int>{};
  final _reportingLinkIds = <int>{};
  String _searchQuery = '';
  LinkStatus? _statusFilter;
  _LinkSortField _sortField = _LinkSortField.name;
  bool _sortAscending = true;
  bool _exporting = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
      builder: (_) =>
          LinkTraceDialog(linkName: link.name, ipAddress: link.ipAddress),
    );
  }

  Future<void> _checkNow(LinkEntity link) async {
    if (_checkingLinkIds.contains(link.id)) return;
    setState(() => _checkingLinkIds.add(link.id));
    try {
      await ref.read(pingMonitorProvider).checkNow(link.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _checkingLinkIds.remove(link.id));
      }
    }
  }

  Widget _buildLinkActionsMenu(LinkEntity link, AppLocalizations l10n) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      tooltip: l10n.actions,
      onSelected: (value) async {
        try {
          switch (value) {
            case 'details':
              context.go('/links/${link.id}');
              break;
            case 'check':
              await _checkNow(link);
              break;
            case 'trace':
              await _showTraceDialog(link);
              break;
            case 'ping':
              await _showPingDialog(link);
              break;
            case 'pause':
              try {
                await ref
                    .read(updateLinkUseCaseProvider)
                    .call(
                      id: link.id,
                      name: link.name,
                      ipAddress: link.ipAddress,
                      site: link.site,
                      type: link.type.name,
                      interval: link.interval,
                      notes: link.notes,
                      monitoringEnabled: !link.monitoringEnabled,
                    );
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
              break;
            case 'notify':
              await ref
                  .read(updateLinkUseCaseProvider)
                  .call(
                    id: link.id,
                    name: link.name,
                    ipAddress: link.ipAddress,
                    site: link.site,
                    type: link.type.name,
                    interval: link.interval,
                    notes: link.notes,
                    notificationsEnabled: !link.notificationsEnabled,
                  );
              break;
            case 'report':
              await _reportLink(link.id);
              break;
            case 'edit':
              await _showEditDialog(link);
              break;
            case 'delete':
              await _confirmDelete(link);
              break;
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'pause',
          child: Row(
            children: [
              Icon(
                link.monitoringEnabled
                    ? Icons.pause_circle_outline
                    : Icons.play_circle_outline,
              ),
              const SizedBox(width: 12),
              Text(link.monitoringEnabled ? l10n.pauseLink : l10n.resumeLink),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'details',
          child: Row(
            children: [
              const Icon(Icons.visibility_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.viewDetails),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'check',
          enabled: !_checkingLinkIds.contains(link.id),
          child: Row(
            children: [
              _checkingLinkIds.contains(link.id)
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.network_ping, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.checkNow),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'trace',
          child: Row(
            children: [
              const Icon(Icons.route_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.trace),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'ping',
          child: Row(
            children: [
              const Icon(Icons.terminal, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.ping),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'notify',
          child: Row(
            children: [
              Icon(
                link.notificationsEnabled
                    ? Icons.notifications_off
                    : Icons.notifications_active,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                link.notificationsEnabled
                    ? l10n.disableNotification
                    : l10n.enableNotification,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'report',
          enabled: !_reportingLinkIds.contains(link.id),
          child: Row(
            children: [
              const Icon(Icons.email_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.reportOutage),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.edit),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.error,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.delete, style: const TextStyle(color: AppColors.error)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _reportLink(int linkId) async {
    if (_reportingLinkIds.contains(linkId)) return;
    final repository = ref.read(linkRepositoryProvider);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _reportingLinkIds.add(linkId));
    try {
      while (mounted) {
        // Fetch saved details rather than sending an outdated card snapshot.
        final current = await repository.getLinkById(linkId);
        if (!mounted) return;
        if (current == null) throw StateError('This link no longer exists');
        final relatedLinks = await repository.getLinks();
        if (!mounted) return;
        final action = await showDialog<LinkReportDecision>(
          context: context,
          builder: (_) => LinkReportPreviewDialog(
            link: current,
            relatedLinks: relatedLinks,
          ),
        );
        if (!mounted || action == null) return;
        if (action.action == LinkReportAction.edit) {
          final saved = await showDialog<bool>(
            context: context,
            builder: (_) => LinkFormDialog(link: current),
          );
          if (saved != true) return;
          continue;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.emailSending)));
        await EmailService.sendLinkProblemReport(action.link);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.emailSent)));
        }
        return;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.emailFailed)));
      }
    } finally {
      if (mounted) setState(() => _reportingLinkIds.remove(linkId));
    }
  }

  Future<void> _showPingDialog(LinkEntity link) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          LinkPingDialog(linkName: link.name, ipAddress: link.ipAddress),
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
    if (confirmed == true && mounted) {
      await ref.read(deleteLinkUseCaseProvider).call(link.id);
    }
  }

  Future<void> _exportLinks() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final links = await ref.read(linkRepositoryProvider).getLinks();
      final saved = await ExportService.exportLinks(_filterAndSort(links));
      if (saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.exportSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final linksAsync = ref.watch(linksStreamProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkspaceHeader(),
        Expanded(
          child: NestedScrollView(
            headerSliverBuilder: (context, inner) => [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    PageHeader(
                      icon: Icons.lan_outlined,
                      compact: true,
                      transparent: true,
                      title: l10n.links,
                      subtitle: l10n.linksSubtitle,
                      actions: [
                        OutlinedButton.icon(
                          onPressed: _exporting ? null : _exportLinks,
                          icon: const Icon(Icons.download_outlined),
                          label: Text(l10n.exportCsv),
                        ),
                        FilledButton.icon(
                          onPressed: _showAddDialog,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addLink),
                        ),
                      ],
                    ),
                    linksAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (links) => Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final count = c.maxWidth >= 900
                                ? 4
                                : c.maxWidth >= 420
                                ? 2
                                : 1;
                            final cards = [
                              StatCard(
                                waves: true,
                                compact: true,
                                title: l10n.totalLinks,
                                value: '${links.length}',
                                icon: Icons.lan_outlined,
                                accentColor: AppColors.primary,
                              ),
                              StatCard(
                                waves: true,
                                compact: true,
                                title: l10n.onlineLinks,
                                value:
                                    '${links.where((l) => l.currentStatus == LinkStatus.online).length}',
                                icon: Icons.check_circle_outline,
                                accentColor: AppColors.success,
                              ),
                              StatCard(
                                waves: true,
                                compact: true,
                                title: l10n.offlineLinks,
                                value:
                                    '${links.where((l) => l.currentStatus == LinkStatus.offline).length}',
                                icon: Icons.error_outline,
                                accentColor: AppColors.error,
                              ),
                              StatCard(
                                waves: true,
                                compact: true,
                                title: LinkStatusBadge.label(
                                  LinkStatus.highLatency,
                                  l10n,
                                ),
                                value:
                                    '${links.where((l) => l.currentStatus == LinkStatus.highLatency).length}',
                                icon: Icons.schedule,
                                accentColor: AppColors.primary,
                              ),
                            ];
                            return Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              children: cards
                                  .map(
                                    (card) => SizedBox(
                                      width:
                                          (c.maxWidth - 16 * (count - 1)) /
                                          count,
                                      child: card,
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: LayoutBuilder(
                            builder: (context, c) {
                              final search = Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _searchController,
                                      decoration: InputDecoration(
                                        hintText: l10n.search,
                                        prefixIcon: const Icon(Icons.search),
                                        suffixIcon: _searchQuery.isEmpty
                                            ? null
                                            : IconButton(
                                                tooltip: l10n.clearFilters,
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(
                                                    () => _searchQuery = '',
                                                  );
                                                },
                                                icon: const Icon(Icons.close),
                                              ),
                                      ),
                                      onChanged: (v) =>
                                          setState(() => _searchQuery = v),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    tooltip: l10n.filter,
                                    icon: const Icon(
                                      Icons.tune,
                                      color: AppColors.primary,
                                    ),
                                    onPressed: () => setState(
                                      () => _filtersVisible = !_filtersVisible,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: _gridView
                                        ? l10n.listView
                                        : l10n.gridView,
                                    icon: Icon(
                                      _gridView
                                          ? Icons.view_list_outlined
                                          : Icons.grid_view_rounded,
                                    ),
                                    onPressed: () =>
                                        setState(() => _gridView = !_gridView),
                                  ),
                                  PopupMenuButton<_LinkSortField>(
                                    tooltip: l10n.sortBy,
                                    icon: Icon(
                                      _sortAscending
                                          ? Icons.sort_by_alpha
                                          : Icons.sort,
                                    ),
                                    onSelected: (field) => setState(() {
                                      if (_sortField == field) {
                                        _sortAscending = !_sortAscending;
                                      } else {
                                        _sortField = field;
                                        _sortAscending = true;
                                      }
                                    }),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: _LinkSortField.name,
                                        child: Text(l10n.linkName),
                                      ),
                                      PopupMenuItem(
                                        value: _LinkSortField.site,
                                        child: Text(
                                          l10n.site,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                              final filters = Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ChoiceChip(
                                      label: Text(l10n.all),
                                      selected: _statusFilter == null,
                                      onSelected: (_) =>
                                          setState(() => _statusFilter = null),
                                    ),
                                    ...LinkStatus.values.map(
                                      (status) => ChoiceChip(
                                        label: Text(
                                          LinkStatusBadge.label(status, l10n),
                                        ),
                                        selected: _statusFilter == status,
                                        onSelected: (_) => setState(
                                          () => _statusFilter = status,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (c.maxWidth >= 1000 && _filtersVisible) {
                                return Row(
                                  children: [
                                    SizedBox(width: 370, child: search),
                                    const SizedBox(width: 16),
                                    Expanded(child: filters),
                                  ],
                                );
                              }
                              return Column(
                                children: [
                                  search,
                                  if (_filtersVisible) ...[
                                    const SizedBox(height: 8),
                                    filters,
                                  ],
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            body: linksAsync.when(
              loading: () =>
                  const SkeletonLoader(height: 400, borderRadius: 12),
              error: (e, _) => ErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(linksStreamProvider),
              ),
              data: (links) {
                final filtered = _filterAndSort(links);
                if (links.isEmpty) {
                  return EmptyState(
                    icon: Icons.lan_outlined,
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
                    action: TextButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _statusFilter = null;
                        });
                      },
                      child: Text(l10n.clearFilters),
                    ),
                  );
                }
                if (_gridView) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final scale =
                            MediaQuery.textScalerOf(context).scale(14) / 14;
                        final columns = LinkOverviewCard.columnsFor(
                          c.maxWidth,
                          scale,
                        );
                        return GridView.builder(
                          key: const PageStorageKey('links-overview-grid'),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 8,
                                mainAxisExtent: 84 * scale,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final link = filtered[index];
                            return LinkOverviewCard(
                              key: ValueKey('link-card-${link.id}'),
                              link: link,
                              actions: _buildLinkActionsMenu(link, l10n),
                              onTap: () => context.go('/links/${link.id}'),
                            );
                          },
                        );
                      },
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final wide = c.maxWidth >= 800;
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${l10n.filterResults}: ${filtered.length}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    '${links.length} ${l10n.totalLinks}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            const Divider(),
                            if (wide)
                              Container(
                                color: AppColors.surfaceLight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(l10n.linkName),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        l10n.ipAddress,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        l10n.site,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 150,
                                      child: Text(l10n.currentStatus),
                                    ),
                                    SizedBox(
                                      width: 110,
                                      child: Text(l10n.latency),
                                    ),
                                    const SizedBox(width: 48),
                                  ],
                                ),
                              ),
                            Expanded(
                              child: ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => const Divider(),
                                itemBuilder: (context, index) {
                                  final link = filtered[index];
                                  final latency =
                                      link.currentStatus.isReachable &&
                                          link.lastLatency != null
                                      ? '${link.lastLatency!.toStringAsFixed(1)} ${l10n.ms}'
                                      : '—';
                                  return InkWell(
                                    onTap: () =>
                                        context.go('/links/${link.id}'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 14,
                                      ),
                                      child: wide
                                          ? Row(
                                              children: [
                                                Expanded(
                                                  flex: 3,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        link.name,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: Theme.of(
                                                          context,
                                                        ).textTheme.titleMedium,
                                                      ),
                                                      Text(
                                                        link.lastCheck == null
                                                            ? l10n.notChecked
                                                            : DateFormatter.formatRelative(
                                                                link.lastCheck!,
                                                                locale:
                                                                    Localizations.localeOf(
                                                                      context,
                                                                    ).languageCode,
                                                              ),
                                                        style: Theme.of(
                                                          context,
                                                        ).textTheme.labelSmall,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    link.ipAddress,
                                                    textAlign: TextAlign.center,
                                                    textDirection:
                                                        TextDirection.ltr,
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    link.site,
                                                    textAlign: TextAlign.center,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 150,
                                                  child: Align(
                                                    alignment:
                                                        AlignmentDirectional
                                                            .centerStart,
                                                    child: LinkStatusBadge(
                                                      status:
                                                          link.currentStatus,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 110,
                                                  child: Text(latency),
                                                ),
                                                _buildLinkActionsMenu(
                                                  link,
                                                  l10n,
                                                ),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        link.name,
                                                        style: Theme.of(
                                                          context,
                                                        ).textTheme.titleMedium,
                                                      ),
                                                    ),
                                                    _buildLinkActionsMenu(
                                                      link,
                                                      l10n,
                                                    ),
                                                  ],
                                                ),
                                                Wrap(
                                                  spacing: 16,
                                                  runSpacing: 8,
                                                  children: [
                                                    Text(
                                                      link.ipAddress,
                                                      textAlign:
                                                          TextAlign.center,
                                                      textDirection:
                                                          TextDirection.ltr,
                                                    ),
                                                    Text(link.site),
                                                  ],
                                                ),
                                                const SizedBox(height: 12),
                                                Wrap(
                                                  spacing: 16,
                                                  runSpacing: 8,
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.center,
                                                  children: [
                                                    LinkStatusBadge(
                                                      status:
                                                          link.currentStatus,
                                                    ),
                                                    Text(latency),
                                                  ],
                                                ),
                                              ],
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

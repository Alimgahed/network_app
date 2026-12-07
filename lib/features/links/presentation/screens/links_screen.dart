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
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_ping_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_trace_dialog.dart';
import 'package:network_app/l10n/app_localizations.dart';
import 'package:network_app/core/services/email_service.dart';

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

  String _statusLabel(LinkStatus status, AppLocalizations l10n) =>
      switch (status) {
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
      builder: (_) =>
          LinkTraceDialog(linkName: link.name, ipAddress: link.ipAddress),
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

  Color _getStatusColor(LinkStatus status) {
    switch (status) {
      case LinkStatus.online:
        return AppColors.success;
      case LinkStatus.offline:
        return AppColors.error;
      case LinkStatus.highLatency:
        return AppColors.warning;
      case LinkStatus.unknown:
        return AppColors.textSecondary;
    }
  }

  Widget _buildLinkActionsMenu(LinkEntity link, AppLocalizations l10n) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      tooltip: l10n.actions,
      onSelected: (value) async {
        switch (value) {
          case 'details':
            context.go('/links/${link.id}');
            break;
          case 'check':
            _checkNow(link);
            break;
          case 'trace':
            _showTraceDialog(link);
            break;
          case 'ping':
            _showPingDialog(link);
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
            try {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('جاري إرسال تقرير الإيميل...')),
                );
              }
              final emailBody = '''
السادة فريق الدعم الفني،
تحية طيبة وبعد،،،

يرجى التكرم بالعلم أنه قد تم رصد مشكلة فنية في أحد خطوط الربط التابعة لشركة مياه الشرب والصرف الصحي بالمنيا، وتفاصيل الخط كالتالي:

📌 اسم خط الربط: ${link.name}
🌐 عنوان الـ IP للخط: ${link.ipAddress}
⚠️ الحالة الحالية: ${_statusLabel(link.currentStatus, l10n)}
🕒 وقت رصد المشكلة: ${DateTime.now().toString().split('.')[0]}

برجاء التفضل باتخاذ اللازم نحو الفحص وسرعة حل المشكلة لضمان استقرار الخدمة واستمرارية العمل.

شاكرين لسيادتكم حسن تعاونكم،
وتفضلوا بقبول فائق الاحترام والتقدير.
''';

              await EmailService.sendProblemReport(
                problemDetails: emailBody,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم إرسال المشكلة بنجاح'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('حدث خطأ أثناء إرسال الإيميل'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
            break;
          case 'edit':
            _showEditDialog(link);
            break;
          case 'delete':
            _confirmDelete(link);
            break;
        }
      },
      itemBuilder: (context) => [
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
          child: Row(
            children: [
              const Icon(Icons.email_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              const Text('إرسال إيميل بالمشكلة'),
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
                  PopupMenuItem(
                    value: _LinkSortField.name,
                    child: Text(l10n.linkName),
                  ),
                  PopupMenuItem(
                    value: _LinkSortField.site,
                    child: Text(l10n.site),
                  ),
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
              return GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 350,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisExtent: 80,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final link = filtered[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () => context.go('/links/${link.id}'),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.md,
                          right: 4,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _getStatusColor(link.currentStatus),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    link.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (link.lastLatency != null)
                                    Text(
                                      '${link.lastLatency!.toStringAsFixed(1)} ${l10n.ms}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            _buildLinkActionsMenu(link, l10n),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

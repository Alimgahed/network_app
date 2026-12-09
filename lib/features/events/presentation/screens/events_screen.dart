import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/empty_state.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/core/widgets/section_banner.dart';
import 'package:network_app/core/widgets/workspace_header.dart';
import 'package:network_app/core/widgets/skeleton_loader.dart';
import 'package:network_app/features/events/data/datasources/event_local_datasource.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});
  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _page = 0;
  Timer? _searchTimer;
  EventType? _typeFilter;
  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _filter(EventType? value) => setState(() {
    _typeFilter = value;
    _page = 0;
  });
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final query = EventQuery(
      search: _searchQuery,
      type: _typeFilter?.name ?? '',
      page: _page,
    );
    final events = ref.watch(eventPageProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkspaceHeader(),
        Expanded(
          child: NestedScrollView(
            headerSliverBuilder: (context, inner) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                  child: Column(
                    children: [
                      SectionBanner(
                        title: l.events,
                        subtitle: l.eventsSubtitle,
                        icon: Icons.monitor_heart_outlined,
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _searchController,
                                      decoration: InputDecoration(
                                        hintText: l.search,
                                        prefixIcon: const Icon(Icons.search),
                                        suffixIcon:
                                            _searchController.text.isEmpty
                                            ? null
                                            : IconButton(
                                                tooltip: l.clearFilters,
                                                icon: const Icon(Icons.close),
                                                onPressed: () {
                                                  _searchTimer?.cancel();
                                                  _searchController.clear();
                                                  setState(() {
                                                    _searchQuery = '';
                                                    _page = 0;
                                                  });
                                                },
                                              ),
                                      ),
                                      onChanged: (value) {
                                        _searchTimer?.cancel();
                                        _searchTimer = Timer(
                                          const Duration(milliseconds: 250),
                                          () {
                                            if (mounted) {
                                              setState(() {
                                                _searchQuery = value;
                                                _page = 0;
                                              });
                                            }
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  PopupMenuButton<String>(
                                    tooltip: l.filterByType,
                                    onSelected: (value) => _filter(
                                      value.isEmpty
                                          ? null
                                          : EventType.values.byName(value),
                                    ),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: '',
                                        child: Text(l.all),
                                      ),
                                      PopupMenuItem(
                                        value: EventType.linkUp.name,
                                        child: Text(l.linkUp),
                                      ),
                                      PopupMenuItem(
                                        value: EventType.linkDown.name,
                                        child: Text(l.linkDown),
                                      ),
                                    ],
                                    icon: const Icon(
                                      Icons.tune,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    ChoiceChip(
                                      label: Text(l.all),
                                      selected: _typeFilter == null,
                                      onSelected: (_) => _filter(null),
                                    ),
                                    ChoiceChip(
                                      avatar: const Icon(
                                        Icons.arrow_upward,
                                        color: AppColors.success,
                                        size: 18,
                                      ),
                                      label: Text(l.linkUp),
                                      selected: _typeFilter == EventType.linkUp,
                                      onSelected: (_) =>
                                          _filter(EventType.linkUp),
                                    ),
                                    ChoiceChip(
                                      avatar: const Icon(
                                        Icons.arrow_downward,
                                        color: AppColors.error,
                                        size: 18,
                                      ),
                                      label: Text(l.linkDown),
                                      selected:
                                          _typeFilter == EventType.linkDown,
                                      onSelected: (_) =>
                                          _filter(EventType.linkDown),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    tooltip: l.previousPage,
                                    onPressed: _page == 0
                                        ? null
                                        : () => setState(() => _page--),
                                    icon: const Icon(Icons.arrow_back),
                                  ),
                                  Text(
                                    '${l.page} ${_page + 1}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  IconButton(
                                    tooltip: l.nextPage,
                                    onPressed:
                                        (events.valueOrNull?.length ?? 0) >
                                            query.size
                                        ? () => setState(() => _page++)
                                        : null,
                                    icon: const Icon(Icons.arrow_forward),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            body: events.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: SkeletonLoader(height: 400, borderRadius: 20),
              ),
              error: (error, _) => ErrorState(
                message: error.toString(),
                onRetry: () => ref.invalidate(eventPageProvider(query)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.event_note,
                    title: _searchQuery.isEmpty && _typeFilter == null
                        ? l.noEvents
                        : l.noResults,
                    description: _searchQuery.isEmpty && _typeFilter == null
                        ? l.noEventsDescription
                        : l.clearFilters,
                  );
                }
                final page = items.take(query.size).toList();
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  itemCount: page.length,
                  itemBuilder: (context, index) =>
                      _EventCard(event: page[index], locale: locale),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.locale});
  final EventEntity event;
  final String locale;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final down = event.eventType == EventType.linkDown;
    final color = down ? AppColors.error : AppColors.success;
    final label = down ? l.linkDown : l.linkUp;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: LayoutBuilder(
            builder: (context, c) {
              final badge = Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              );
              final info = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.linkName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.message,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              );
              final time = Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormatter.formatDateTime(
                            event.timestamp,
                            locale: locale,
                          ),
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormatter.formatRelative(
                            event.timestamp,
                            locale: locale,
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              );
              final icon = Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  down ? Icons.arrow_downward : Icons.arrow_upward,
                  color: color,
                  size: 24,
                ),
              );
              if (c.maxWidth < 750) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [icon, const SizedBox(width: 12), badge]),
                    const SizedBox(height: 12),
                    info,
                    const SizedBox(height: 14),
                    time,
                  ],
                );
              }
              return Row(
                children: [
                  icon,
                  const SizedBox(width: 12),
                  badge,
                  const SizedBox(width: 18),
                  Expanded(child: info),
                  const SizedBox(width: 24),
                  Container(width: 1, height: 44, color: AppColors.border),
                  const SizedBox(width: 24),
                  SizedBox(width: 220, child: time),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

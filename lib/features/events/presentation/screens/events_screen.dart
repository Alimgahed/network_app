import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/empty_state.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/core/widgets/page_header.dart';
import 'package:network_app/core/widgets/skeleton_loader.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Event log timeline screen.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  EventType? _typeFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventEntity> _filter(List<EventEntity> events) {
    return events.where((event) {
      if (_typeFilter != null && event.eventType != _typeFilter) return false;
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return event.linkName.toLowerCase().contains(q) ||
          event.message.toLowerCase().contains(q);
    }).toList();
  }

  String _eventTypeLabel(EventType type, AppLocalizations l10n) => switch (type) {
        EventType.linkDown => l10n.linkDown,
        EventType.linkUp => l10n.linkUp,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final eventsAsync = ref.watch(eventsStreamProvider);
    final locale = Localizations.localeOf(context).languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.eventLogs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              DropdownButton<EventType?>(
                value: _typeFilter,
                hint: Text(l10n.filterByType),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.all)),
                  DropdownMenuItem(value: EventType.linkDown, child: Text(l10n.linkDown)),
                  DropdownMenuItem(value: EventType.linkUp, child: Text(l10n.linkUp)),
                ],
                onChanged: (v) => setState(() => _typeFilter = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: eventsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: SkeletonLoader(height: 400, borderRadius: 12),
            ),
            error: (e, _) => ErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(eventsStreamProvider),
            ),
            data: (events) {
              final filtered = _filter(events);
              if (events.isEmpty) {
                return EmptyState(
                  icon: Icons.event_note,
                  title: l10n.noEvents,
                  description: l10n.noEventsDescription,
                );
              }
              if (filtered.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  title: l10n.noResults,
                  description: l10n.clearFilters,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final event = filtered[index];
                  final isDown = event.eventType == EventType.linkDown;
                  final isLast = index == filtered.length - 1;
                  return _TimelineItem(
                    event: event,
                    isDown: isDown,
                    isLast: isLast,
                    locale: locale,
                    typeLabel: _eventTypeLabel(event.eventType, l10n),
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

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.event,
    required this.isDown,
    required this.isLast,
    required this.locale,
    required this.typeLabel,
  });

  final EventEntity event;
  final bool isDown;
  final bool isLast;
  final String locale;
  final String typeLabel;

  @override
  Widget build(BuildContext context) {
    final color = isDown ? AppColors.error : AppColors.success;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.border.withValues(alpha: 0.4),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(
                      isDown ? Icons.arrow_downward : Icons.arrow_upward,
                      color: color,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                typeLabel,
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                event.linkName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(event.message, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormatter.formatDateTime(event.timestamp, locale: locale),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          DateFormatter.formatRelative(event.timestamp),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

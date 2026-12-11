import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/create_event_screen.dart';
import 'package:frontend/ui/features/organizer/views/event_detail_screen.dart';

enum _EventFilter {
  all('All Events'),
  upcoming('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const _EventFilter(this.label);
  final String label;
}

/// Lists all events created by the logged-in organizer with search, filters,
/// quotation counts, and safe edit/cancel actions.
class MyEventsTab extends StatefulWidget {
  const MyEventsTab({super.key});

  @override
  State<MyEventsTab> createState() => _MyEventsTabState();
}

class _MyEventsTabState extends State<MyEventsTab> {
  final _searchController = TextEditingController();
  _EventFilter _filter = _EventFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmCancelEvent(EventModel event) async {
    final orgVm = EventFlexScope.of(context).organizerViewModel;
    if (orgVm.eventHasConfirmedBookings(event.id)) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: EventFlexTheme.surfaceWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Confirmed Bookings Active'),
          content: const Text(
            'This event has active confirmed bookings. To prevent inconsistent state, please review and cancel individual bookings from My Bookings before cancelling the entire event.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: EventFlexTheme.primaryPurple,
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                orgVm.setTab(2);
              },
              child: const Text('Go to Bookings'),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Cancel Event?'),
        content: Text(
          'Are you sure you want to cancel "${event.name}"? Open service requirements will also be marked cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Event'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.errorRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancel Event'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      orgVm.cancelEvent(event.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${event.name}" marked as cancelled.')),
      );
    }
  }

  void _openEditEvent(EventModel event) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;
    if (event.status != EventStatus.upcoming) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completed or cancelled events cannot be edited.'),
        ),
      );
      return;
    }
    if (orgVm.eventHasConfirmedBookings(event.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Confirmed bookings exist for this event. Use Event Details to add new requirements without altering booked items.',
          ),
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EventDetailScreen(eventId: event.id),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateEventScreen(existingEvent: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;
    final query = _searchController.text.trim().toLowerCase();

    final events = orgVm.events.where((e) {
      final matchesFilter = switch (_filter) {
        _EventFilter.all => true,
        _EventFilter.upcoming => e.status == EventStatus.upcoming,
        _EventFilter.completed => e.status == EventStatus.completed,
        _EventFilter.cancelled => e.status == EventStatus.cancelled,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return e.name.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Events'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CreateEventScreen(),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: EventFlexTheme.primaryPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Event'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search events by name...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _EventFilter.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final f = _EventFilter.values[index];
                            final selected = _filter == f;
                            return ChoiceChip(
                              label: Text(f.label),
                              selected: selected,
                              selectedColor: EventFlexTheme.primaryPurpleLight,
                              onSelected: (_) => setState(() => _filter = f),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: events.isEmpty
                      ? EmptyStateView(
                          icon: Icons.event_note_outlined,
                          title: orgVm.events.isEmpty
                              ? 'No events yet'
                              : 'No matching events',
                          subtitle: orgVm.events.isEmpty
                              ? 'No events yet. Create your first event to get started.'
                              : 'Try clearing your search or switching the event filter.',
                          actionLabel: 'Create New Event',
                          onAction: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CreateEventScreen(),
                              ),
                            );
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                          itemCount: events.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final event = events[index];
                            final quoteCount =
                                orgVm.receivedQuotationsCountForEvent(event.id);
                            final bookingCount =
                                orgVm.bookingsForEvent(event.id).length;

                            return SurfaceCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        EventDetailScreen(eventId: event.id),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color:
                                              EventFlexTheme.primaryPurpleLight,
                                          borderRadius:
                                              BorderRadius.circular(11),
                                        ),
                                        child: Icon(
                                          event.category.icon,
                                          color: EventFlexTheme.primaryPurple,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              event.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${event.category.label} • ${AppFormatters.dateRange(event.startDateTime, event.endDateTime, isMultiDay: event.isMultiDay)}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      StatusBadge.event(event.status),
                                      PopupMenuButton<String>(
                                        tooltip: 'Event actions',
                                        onSelected: (value) {
                                          if (value == 'view') {
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    EventDetailScreen(
                                                  eventId: event.id,
                                                ),
                                              ),
                                            );
                                          } else if (value == 'edit') {
                                            _openEditEvent(event);
                                          } else if (value == 'cancel') {
                                            _confirmCancelEvent(event);
                                          }
                                        },
                                        itemBuilder: (_) => [
                                          const PopupMenuItem(
                                            value: 'view',
                                            child: Text('View details & services'),
                                          ),
                                          if (event.status ==
                                              EventStatus.upcoming)
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Edit event details'),
                                            ),
                                          if (event.status ==
                                              EventStatus.upcoming)
                                            const PopupMenuItem(
                                              value: 'cancel',
                                              child: Text('Cancel event'),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${event.venue.shortLocation} • ${event.guestCount} guests • ${AppFormatters.currencyRange(event.minBudgetInr, event.maxBudgetInr)}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: event.requirements
                                        .map(
                                          (r) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: EventFlexTheme
                                                  .scaffoldBackground,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              r.category.label,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: EventFlexTheme
                                                    .textSecondary,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        '$quoteCount quotation(s) received',
                                        style: const TextStyle(
                                          color: EventFlexTheme.primaryPurple,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Text(
                                        '$bookingCount booking(s)',
                                        style: const TextStyle(
                                          color: EventFlexTheme.accentBlue,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

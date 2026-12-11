import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/booking_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/my_quotations_screen.dart';

/// My Bookings tab displaying confirmed, in-progress, pending, completed,
/// and cancelled bookings with status and event filters.
class BookingsTab extends StatefulWidget {
  const BookingsTab({super.key});

  @override
  State<BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<BookingsTab> {
  BookingStatus? _statusFilter;
  String? _eventFilterId;

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    final filtered = orgVm.bookings.where((b) {
      if (_statusFilter != null && b.status != _statusFilter) return false;
      if (_eventFilterId != null && b.eventId != _eventFilterId) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MyQuotationsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.request_quote_outlined, size: 18),
            label: Text('Quotations (${orgVm.pendingQuotationsCount})'),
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
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String?>(
                        initialValue: _eventFilterId,
                        decoration: const InputDecoration(
                          labelText: 'Filter by event',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Events'),
                          ),
                          ...orgVm.events.map(
                            (e) => DropdownMenuItem<String?>(
                              value: e.id,
                              child: Text(
                                e.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _eventFilterId = v),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: _statusFilter == null,
                              selectedColor: EventFlexTheme.primaryPurpleLight,
                              onSelected: (_) =>
                                  setState(() => _statusFilter = null),
                            ),
                            const SizedBox(width: 8),
                            ...BookingStatus.values.map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(s.label),
                                  selected: _statusFilter == s,
                                  selectedColor:
                                      EventFlexTheme.primaryPurpleLight,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = s),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? EmptyStateView(
                          icon: Icons.bookmark_border_rounded,
                          title: 'No bookings match this filter',
                          subtitle:
                              'Review and accept a quotation to confirm a booking with a Service Owner.',
                          actionLabel: 'View Quotations',
                          onAction: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const MyQuotationsScreen(),
                              ),
                            );
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final b = filtered[index];
                            return SurfaceCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        BookingDetailScreen(bookingId: b.id),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        b.bookingReference,
                                        style: const TextStyle(
                                          color: EventFlexTheme.primaryPurple,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      StatusBadge.booking(b.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    b.businessName,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${b.eventName} • ${b.category.label}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        AppFormatters.currency(
                                            b.agreedAmountInr),
                                        style: const TextStyle(
                                          color: EventFlexTheme.textPrimary,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          b.scheduleSummary,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: EventFlexTheme.scaffoldBackground,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      b.latestProgressUpdate,
                                      style: const TextStyle(
                                        color: EventFlexTheme.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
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

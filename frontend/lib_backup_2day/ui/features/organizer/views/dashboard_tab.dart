import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/booking_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/business_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/create_event_screen.dart';
import 'package:frontend/ui/features/organizer/views/discover_businesses_screen.dart';
import 'package:frontend/ui/features/organizer/views/event_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/my_quotations_screen.dart';
import 'package:frontend/ui/features/organizer/views/notifications_sheet.dart';

/// Organizer Home Dashboard displaying real-time derived metrics,
/// quick actions, upcoming events, recent bookings, and recommended demo businesses.
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = EventFlexScope.of(context);
    final authVm = scope.authViewModel;
    final orgVm = scope.organizerViewModel;
    final user = authVm.currentUser;
    final greeting = AppFormatters.greetingForHour(DateTime.now().hour);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: EventFlexTheme.primaryPurple,
          onRefresh: () => orgVm.initialize(
            organizerId: user?.id ?? 'org-demo-1',
            forceRefresh: true,
          ),
          child: orgVm.isLoading && orgVm.events.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth > 900 ? 920.0 : 680.0;
                    final isWide = constraints.maxWidth > 620;

                    return Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxW),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                          children: [
                            // Top header: Greeting, Avatar & Notifications
                            Row(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(24),
                                  onTap: () => orgVm.setTab(4),
                                  child: CircleAvatar(
                                    radius: 23,
                                    backgroundColor:
                                        EventFlexTheme.primaryPurpleLight,
                                    child: Text(
                                      user?.initials ?? 'EF',
                                      style: const TextStyle(
                                        color: EventFlexTheme.primaryPurple,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$greeting, ${user?.firstName ?? 'Organizer'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      Text(
                                        'Plan events & coordinate trusted service pros',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Notifications',
                                  onPressed: () =>
                                      showNotificationsSheet(context),
                                  icon: Badge.count(
                                    count: orgVm.unreadNotificationsCount,
                                    isLabelVisible:
                                        orgVm.unreadNotificationsCount > 0,
                                    backgroundColor:
                                        EventFlexTheme.primaryPurple,
                                    child: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: EventFlexTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // Prominent Create New Event CTA
                            SurfaceCard(
                              backgroundColor: EventFlexTheme.primaryPurpleLight
                                  .withValues(alpha: 0.65),
                              borderColor: EventFlexTheme.primaryPurple
                                  .withValues(alpha: 0.2),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Ready to organize your next function?',
                                              style: TextStyle(
                                                color:
                                                    EventFlexTheme.textPrimary,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Add event details, specify required services, and invite quotations.',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isWide) const SizedBox(width: 16),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  PrimaryButton(
                                    label: 'Create New Event',
                                    icon: Icons.add_circle_outline_rounded,
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const CreateEventScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Derived KPI Row: Total Events, Active Bookings, Pending Quotations
                            Row(
                              children: [
                                Expanded(
                                  child: MetricStatCard(
                                    label: 'Total events',
                                    value: '${orgVm.totalEventsCount}',
                                    icon: Icons.event_rounded,
                                    accentColor: EventFlexTheme.primaryPurple,
                                    accentSurface:
                                        EventFlexTheme.primaryPurpleLight,
                                    onTap: () => orgVm.setTab(1),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: MetricStatCard(
                                    label: 'Active bookings',
                                    value: '${orgVm.activeBookingsCount}',
                                    icon: Icons.bookmark_added_rounded,
                                    accentColor: EventFlexTheme.accentBlue,
                                    accentSurface:
                                        EventFlexTheme.accentBlueLight,
                                    onTap: () => orgVm.setTab(2),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: MetricStatCard(
                                    label: 'Pending quotes',
                                    value: '${orgVm.pendingQuotationsCount}',
                                    icon: Icons.request_quote_rounded,
                                    accentColor: EventFlexTheme.warningAmber,
                                    accentSurface: EventFlexTheme.warningBg,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const MyQuotationsScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // Quick Access Strip
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _QuickAccessButton(
                                  icon: Icons.event_note_rounded,
                                  label: 'My Events',
                                  color: EventFlexTheme.primaryPurple,
                                  onTap: () => orgVm.setTab(1),
                                ),
                                _QuickAccessButton(
                                  icon: Icons.bookmark_rounded,
                                  label: 'My Bookings',
                                  color: EventFlexTheme.accentBlue,
                                  onTap: () => orgVm.setTab(2),
                                ),
                                _QuickAccessButton(
                                  icon: Icons.request_quote_outlined,
                                  label: 'My Quotations',
                                  color: EventFlexTheme.warningAmber,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const MyQuotationsScreen(),
                                      ),
                                    );
                                  },
                                ),
                                _QuickAccessButton(
                                  icon: Icons.store_mall_directory_outlined,
                                  label: 'Discover Pros',
                                  color: EventFlexTheme.successGreen,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const DiscoverBusinessesScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Upcoming Events
                            _SectionHeader(
                              title: 'Upcoming Events',
                              actionLabel: 'See all',
                              onAction: () => orgVm.setTab(1),
                            ),
                            const SizedBox(height: 10),
                            if (orgVm.upcomingEvents.isEmpty)
                              SurfaceCard(
                                child: EmptyStateView(
                                  icon: Icons.event_busy_rounded,
                                  title: 'No events yet',
                                  subtitle:
                                      'No events yet. Create your first event to get started.',
                                  actionLabel: 'Create New Event',
                                  onAction: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const CreateEventScreen(),
                                      ),
                                    );
                                  },
                                ),
                              )
                            else
                              ...orgVm.upcomingEvents.take(3).map(
                                    (event) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: SurfaceCard(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => EventDetailScreen(
                                                eventId: event.id,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: EventFlexTheme
                                                        .primaryPurpleLight,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: Icon(
                                                    event.category.icon,
                                                    color: EventFlexTheme
                                                        .primaryPurple,
                                                    size: 20,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        event.name,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleMedium,
                                                      ),
                                                      Text(
                                                        '${AppFormatters.dateRange(event.startDateTime, event.endDateTime, isMultiDay: event.isMultiDay)} • ${event.venue.city}',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                StatusBadge.event(event.status),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.people_outline_rounded,
                                                  size: 15,
                                                  color:
                                                      EventFlexTheme.textMuted,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${event.guestCount} guests',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall,
                                                ),
                                                const SizedBox(width: 14),
                                                Icon(
                                                  Icons.checklist_rounded,
                                                  size: 15,
                                                  color:
                                                      EventFlexTheme.textMuted,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${event.confirmedRequirementsCount}/${event.requirements.length} services booked',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                            const SizedBox(height: 20),

                            // Recently Updated Bookings
                            _SectionHeader(
                              title: 'Recently Updated Bookings',
                              actionLabel: 'My Bookings',
                              onAction: () => orgVm.setTab(2),
                            ),
                            const SizedBox(height: 10),
                            if (orgVm.recentlyUpdatedBookings.isEmpty)
                              const SurfaceCard(
                                child: EmptyStateView(
                                  icon: Icons.bookmark_border_rounded,
                                  title: 'No bookings yet',
                                  subtitle:
                                      'Accept a received quotation to confirm a booking and track service progress here.',
                                ),
                              )
                            else
                              ...orgVm.recentlyUpdatedBookings.take(2).map(
                                    (booking) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: SurfaceCard(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  BookingDetailScreen(
                                                bookingId: booking.id,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    booking.businessName,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleMedium,
                                                  ),
                                                ),
                                                StatusBadge.booking(
                                                    booking.status),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${booking.eventName} • ${booking.category.label} • ${booking.bookingReference}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                            const SizedBox(height: 8),
                                            Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: EventFlexTheme
                                                    .scaffoldBackground,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                booking.latestProgressUpdate,
                                                style: const TextStyle(
                                                  color: EventFlexTheme
                                                      .textSecondary,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                            const SizedBox(height: 20),

                            // Recommended Service Businesses (Demo Data)
                            _SectionHeader(
                              title: 'Recommended Service Businesses',
                              actionLabel: 'Browse all',
                              onAction: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const DiscoverBusinessesScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Sample demo listings for exploration',
                              style: TextStyle(
                                color: EventFlexTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 174,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: orgVm.recommendedBusinesses.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final biz =
                                      orgVm.recommendedBusinesses[index];
                                  return SizedBox(
                                    width: 248,
                                    child: SurfaceCard(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                BusinessDetailScreen(
                                              businessId: biz.id,
                                            ),
                                          ),
                                        );
                                      },
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 38,
                                                height: 38,
                                                decoration: BoxDecoration(
                                                  color: EventFlexTheme
                                                      .accentBlueLight,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  biz.primaryCategory.icon,
                                                  color:
                                                      EventFlexTheme.accentBlue,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  biz.primaryCategory.label,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: EventFlexTheme
                                                        .accentBlue,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              if (biz.demoRating != null)
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.star_rounded,
                                                      size: 15,
                                                      color: EventFlexTheme
                                                          .warningAmber,
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Text(
                                                      biz.demoRating!
                                                          .toStringAsFixed(1),
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            biz.businessName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            biz.shortDescription,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                          const Spacer(),
                                          Row(
                                            children: [
                                              Text(
                                                biz.startingPriceInr != null
                                                    ? 'From ${AppFormatters.currency(biz.startingPriceInr!)}'
                                                    : 'Custom pricing',
                                                style: const TextStyle(
                                                  color: EventFlexTheme
                                                      .primaryPurple,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const Spacer(),
                                              const Text(
                                                'Demo',
                                                style: TextStyle(
                                                  color:
                                                      EventFlexTheme.textMuted,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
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
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: EventFlexTheme.primaryPurple,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  const _QuickAccessButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: EventFlexTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EventFlexTheme.borderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                color: EventFlexTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

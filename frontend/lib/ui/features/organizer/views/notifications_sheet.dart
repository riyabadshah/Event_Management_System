import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/notification_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/features/organizer/views/booking_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/event_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/quotation_detail_screen.dart';

/// Modal bottom sheet displaying organizer notifications with mark-read and deep-link actions.
Future<void> showNotificationsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EventFlexTheme.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => const _NotificationsSheetBody(),
  );
}

class _NotificationsSheetBody extends StatelessWidget {
  const _NotificationsSheetBody();

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return ListenableBuilder(
          listenable: orgVm,
          builder: (context, _) {
            final items = orgVm.notifications;
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EventFlexTheme.borderSubtle,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notifications',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${orgVm.unreadNotificationsCount} unread • Demo updates',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (orgVm.unreadNotificationsCount > 0)
                        TextButton(
                          onPressed: orgVm.markAllNotificationsRead,
                          child: const Text('Mark all read'),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: items.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.notifications_none_rounded,
                          title: 'No notifications yet',
                          subtitle:
                              'Quotation updates, booking confirmations, and event reminders will appear here.',
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return _NotificationTile(
                              notification: item,
                              onTap: () {
                                orgVm.markNotificationRead(item.id);
                                Navigator.of(context).pop();
                                _navigateToTarget(context, item);
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _navigateToTarget(BuildContext context, AppNotification item) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;
    final relatedId = item.relatedId;
    if (relatedId == null) return;

    if (item.type == NotificationType.quotationReceived ||
        item.type == NotificationType.quotationDecision) {
      final quote = orgVm.findQuotationById(relatedId);
      if (quote != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => QuotationDetailScreen(quotationId: quote.id),
          ),
        );
      }
      return;
    }

    if (item.type == NotificationType.bookingConfirmed ||
        item.type == NotificationType.bookingProgress ||
        item.type == NotificationType.bookingCompleted) {
      final booking = orgVm.findBookingById(relatedId);
      if (booking != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BookingDetailScreen(bookingId: booking.id),
          ),
        );
      }
      return;
    }

    if (item.type == NotificationType.eventReminder) {
      final event = orgVm.findEventById(relatedId);
      if (event != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EventDetailScreen(eventId: event.id),
          ),
        );
      }
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, accent, surface) = switch (notification.type) {
      NotificationType.quotationReceived ||
      NotificationType.quotationDecision =>
        (
          Icons.request_quote_rounded,
          EventFlexTheme.primaryPurple,
          EventFlexTheme.primaryPurpleLight,
        ),
      NotificationType.bookingConfirmed ||
      NotificationType.bookingProgress ||
      NotificationType.bookingCompleted =>
        (
          Icons.check_circle_outline_rounded,
          EventFlexTheme.accentBlue,
          EventFlexTheme.accentBlueLight,
        ),
      NotificationType.eventReminder => (
          Icons.event_rounded,
          EventFlexTheme.successGreen,
          EventFlexTheme.successBg,
        ),
    };

    return SurfaceCard(
      onTap: onTap,
      backgroundColor: notification.isRead
          ? EventFlexTheme.surfaceWhite
          : EventFlexTheme.primaryPurpleLight.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: const TextStyle(
                          color: EventFlexTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!notification.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: EventFlexTheme.primaryPurple,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: const TextStyle(
                    color: EventFlexTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.relativeTime(notification.timestamp),
                  style: const TextStyle(
                    color: EventFlexTheme.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

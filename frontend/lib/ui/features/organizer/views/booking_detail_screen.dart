import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/business_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/messages_tab.dart';
import 'package:frontend/ui/features/organizer/views/quotation_detail_screen.dart';

/// Booking Detail and read-only Service Progress Timeline published by the
/// Service Owner. Organizers cannot directly alter internal staff duties.
class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _showSupportDialog(
    BuildContext context,
    BookingModel booking,
  ) async {
    final issueCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Request Assistance (Demo)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report a concern or request support for ${booking.bookingReference} (${booking.businessName}).',
              style: const TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: issueCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Describe the issue',
                hintText: 'Schedule delay, scope question, etc.',
              ),
            ),
          ],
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Demo support ticket logged locally. Connect a backend to route tickets to support.',
                  ),
                  backgroundColor: EventFlexTheme.accentBlue,
                ),
              );
            },
            child: const Text('Submit Ticket'),
          ),
        ],
      ),
    );
    issueCtrl.dispose();
  }

  Future<void> _confirmCancelBooking(
    BuildContext context,
    BookingModel booking,
  ) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Cancel Booking?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cancel booking ${booking.bookingReference} with ${booking.businessName}? Refer to the quotation cancellation terms.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Cancellation reason',
                hintText: 'Event rescheduled, scope changed, etc.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Booking'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.errorRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();

    if (confirmed == true && context.mounted) {
      EventFlexScope.of(context).organizerViewModel.cancelBooking(
            booking.id,
            reason: reason.isEmpty ? 'Cancelled by organizer' : reason,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking marked as cancelled.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = EventFlexScope.of(context);
    final orgVm = scope.organizerViewModel;

    return ListenableBuilder(
      listenable: orgVm,
      builder: (context, _) {
        final booking = orgVm.findBookingById(bookingId);
        if (booking == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Booking Details')),
            body: const EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'Booking not found',
              subtitle: 'This booking could not be located in your session.',
            ),
          );
        }

        final linkedQuote = orgVm.findQuotationById(booking.quotationId);
        final linkedBiz = orgVm.findBusinessById(booking.businessId);
        final completedStages =
            booking.progressUpdates.map((u) => u.stage).toSet();

        return Scaffold(
          appBar: AppBar(
            title: Text(booking.bookingReference),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                  children: [
                    if (booking.isDemoData) ...[
                      const DemoModeBanner(
                        title: 'Demo Booking & Progress Updates',
                        description:
                            'Progress milestones below represent updates published by the Service Owner. Organizers view progress here without modifying internal staff duties.',
                      ),
                      const SizedBox(height: 14),
                    ],
                    SurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  booking.businessName,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              StatusBadge.booking(booking.status),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Owner: ${booking.ownerName} • ${booking.category.label}',
                            style: const TextStyle(
                              color: EventFlexTheme.primaryPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Divider(height: 24),
                          _DetailItem(
                            label: 'Event',
                            value: booking.eventName,
                          ),
                          _DetailItem(
                            label: 'Schedule',
                            value:
                                '${AppFormatters.shortDate(booking.eventDateTime)} • ${booking.scheduleSummary}',
                          ),
                          _DetailItem(
                            label: 'Venue',
                            value: booking.venueName,
                          ),
                          _DetailItem(
                            label: 'Agreed Quotation Amount',
                            value:
                                AppFormatters.currency(booking.agreedAmountInr),
                          ),
                          _DetailItem(
                            label: 'Team Summary (Shared by Service Owner)',
                            value: booking.teamAssignmentSummary,
                          ),
                          if (booking.cancellationReason != null)
                            _DetailItem(
                              label: 'Cancellation Reason',
                              value: booking.cancellationReason!,
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (linkedBiz != null)
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => BusinessDetailScreen(
                                          businessId: linkedBiz.id,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.storefront_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Business Profile'),
                                ),
                              if (linkedQuote != null)
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => QuotationDetailScreen(
                                          quotationId: linkedQuote.id,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.request_quote_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Accepted Quotation'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Service Progress Timeline (Section 16)
                    SurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Service Progress Timeline',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              Text(
                                '${(booking.stageCompletionRatio * 100).round()}%',
                                style: const TextStyle(
                                  color: EventFlexTheme.primaryPurple,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: booking.stageCompletionRatio,
                              minHeight: 7,
                              backgroundColor:
                                  EventFlexTheme.scaffoldBackground,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                EventFlexTheme.primaryPurple,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...ProgressStage.values.map((stage) {
                            final update = booking.progressUpdates
                                .cast<BookingProgressUpdate?>()
                                .lastWhere(
                                  (u) => u?.stage == stage,
                                  orElse: () => null,
                                );
                            final isReached = completedStages.contains(stage);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isReached
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 20,
                                    color: isReached
                                        ? EventFlexTheme.successGreen
                                        : EventFlexTheme.textMuted,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          stage.label,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: isReached
                                                ? EventFlexTheme.textPrimary
                                                : EventFlexTheme.textMuted,
                                          ),
                                        ),
                                        if (update != null) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            update.message,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${update.businessName} • ${AppFormatters.dateTime(update.timestamp)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ] else
                                          const Text(
                                            'Awaiting update from Service Owner',
                                            style: TextStyle(
                                              color: EventFlexTheme.textMuted,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        if (linkedBiz != null)
                          Expanded(
                            child: PrimaryButton(
                              label: 'Message Service Owner',
                              icon: Icons.chat_bubble_outline_rounded,
                              onPressed: () {
                                final thread = orgVm.startOrOpenConversation(
                                  organizerId:
                                      scope.authViewModel.currentUser?.id ??
                                          'org-demo-1',
                                  business: linkedBiz,
                                  eventName: booking.eventName,
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ConversationScreen(
                                      conversationId: thread.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        if (linkedBiz != null) const SizedBox(width: 10),
                        Expanded(
                          child: SecondaryButton(
                            label: 'Report / Support',
                            icon: Icons.support_agent_rounded,
                            onPressed: () =>
                                _showSupportDialog(context, booking),
                          ),
                        ),
                      ],
                    ),
                    if (booking.status.isActive) ...[
                      const SizedBox(height: 10),
                      SecondaryButton(
                        label: 'Cancel Booking',
                        color: EventFlexTheme.errorRed,
                        icon: Icons.cancel_outlined,
                        onPressed: () =>
                            _confirmCancelBooking(context, booking),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: EventFlexTheme.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: EventFlexTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

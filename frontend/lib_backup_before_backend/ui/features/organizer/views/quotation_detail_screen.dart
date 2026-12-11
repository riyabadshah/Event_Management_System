import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/booking_detail_screen.dart';

/// Detailed Quotation inspection screen supporting Accept (with booking creation
/// and conflict guard) and Reject (with optional reason).
class QuotationDetailScreen extends StatelessWidget {
  const QuotationDetailScreen({super.key, required this.quotationId});

  final String quotationId;

  Future<void> _handleAccept(
    BuildContext context,
    QuotationModel quote,
  ) async {
    final orgVm = EventFlexScope.of(context).organizerViewModel;
    final hasConflict = orgVm.requirementHasActiveBooking(quote.requirementId);

    if (hasConflict) {
      final reasonCtrl = TextEditingController(
        text: 'Switched to ${quote.businessName} quotation.',
      );
      final replaceConfirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: EventFlexTheme.surfaceWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Existing Booking Detected'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This service requirement already has an active confirmed booking. To prevent conflicting bookings, accepting this proposal will cancel the previous booking for this requirement.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'Replacement / cancellation reason',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep Current Booking'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: EventFlexTheme.primaryPurple,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Replace & Confirm'),
            ),
          ],
        ),
      );
      final reason = reasonCtrl.text.trim();
      reasonCtrl.dispose();

      if (replaceConfirmed == true && context.mounted) {
        final booking = orgVm.replaceBookingWithQuotation(
          newQuotationId: quote.id,
          cancellationReason:
              reason.isEmpty ? 'Replaced with another proposal.' : reason,
        );
        if (booking != null && context.mounted) {
          _onBookingCreated(context, booking.id, booking.bookingReference);
        }
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Confirm Booking from Quotation?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ConfirmDetail(label: 'Business', value: quote.businessName),
            _ConfirmDetail(label: 'Event', value: quote.eventName),
            _ConfirmDetail(label: 'Service', value: quote.category.label),
            _ConfirmDetail(
              label: 'Total Quoted Price',
              value: quote.quotedPriceInr != null
                  ? AppFormatters.currency(quote.quotedPriceInr!)
                  : 'N/A',
            ),
            const SizedBox(height: 8),
            Text(
              'Terms: ${quote.paymentTerms}',
              style: const TextStyle(
                fontSize: 12.5,
                color: EventFlexTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.successGreen,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Accept & Create Booking'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final booking = orgVm.acceptQuotation(quote.id);
      if (booking != null && context.mounted) {
        _onBookingCreated(context, booking.id, booking.bookingReference);
      }
    }
  }

  void _onBookingCreated(
    BuildContext context,
    String bookingId,
    String reference,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking $reference created (demo mode — no payment collected).',
        ),
        backgroundColor: EventFlexTheme.successGreen,
      ),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => BookingDetailScreen(bookingId: bookingId),
      ),
    );
  }

  Future<void> _handleReject(
    BuildContext context,
    QuotationModel quote,
  ) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Reject Quotation?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reject the quotation from ${quote.businessName}? It will remain in your quotation history.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Rejection reason (optional)',
                hintText: 'e.g. Budget above target, date changed',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.errorRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reject Quotation'),
          ),
        ],
      ),
    );
    final reason = reasonCtrl.text;
    reasonCtrl.dispose();

    if (confirmed == true && context.mounted) {
      EventFlexScope.of(context)
          .organizerViewModel
          .rejectQuotation(quote.id, reason: reason);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quotation marked as rejected.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    return ListenableBuilder(
      listenable: orgVm,
      builder: (context, _) {
        final quote = orgVm.findQuotationById(quotationId);
        if (quote == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Quotation Details')),
            body: const EmptyStateView(
              icon: Icons.request_quote_outlined,
              title: 'Quotation not found',
              subtitle: 'This quotation could not be found in the current session.',
            ),
          );
        }

        final effectiveStatus =
            quote.isExpired && quote.status == QuotationStatus.received
                ? QuotationStatus.expired
                : quote.status;
        final canDecide =
            effectiveStatus == QuotationStatus.received && !quote.isExpired;

        return Scaffold(
          appBar: AppBar(title: const Text('Quotation Details')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                  children: [
                    if (quote.isDemoData) ...[
                      const DemoModeBanner(
                        title: 'Demo Quotation Proposal',
                        description:
                            'Amounts, terms, and breakdown items are sample demo data. No real payment is processed when confirming a booking.',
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
                                  quote.businessName,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              StatusBadge.quotation(effectiveStatus),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Owner: ${quote.ownerName} • ${quote.category.label}',
                            style: const TextStyle(
                              color: EventFlexTheme.primaryPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Event: ${quote.eventName}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Quoted Price',
                                    style: TextStyle(
                                      color: EventFlexTheme.textMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    quote.quotedPriceInr != null
                                        ? AppFormatters.currency(
                                            quote.quotedPriceInr!)
                                        : 'Pending Service Owner reply',
                                    style: const TextStyle(
                                      color: EventFlexTheme.textPrimary,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Proposed: ${AppFormatters.shortDate(quote.proposalDate)}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    'Valid until: ${AppFormatters.shortDate(quote.validUntil)}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            quote.serviceDescription,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          _ConfirmDetail(
                            label: 'Proposed Schedule',
                            value: quote.proposedSchedule,
                          ),
                          _ConfirmDetail(
                            label: 'Proposed Team Size',
                            value: quote.proposedTeamSize,
                          ),
                          if (quote.rejectionReason != null)
                            _ConfirmDetail(
                              label: 'Rejection Reason',
                              value: quote.rejectionReason!,
                            ),
                        ],
                      ),
                    ),
                    if (quote.priceBreakdown.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Price Breakdown',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            ...quote.priceBreakdown.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.label,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            item.quantityInfo,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.currency(item.amountInr),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inclusions, Exclusions & Terms',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          if (quote.includedServices.isNotEmpty) ...[
                            const Text(
                              'Included Services',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: EventFlexTheme.successGreen,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...quote.includedServices.map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('• $s'),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (quote.excludedServices.isNotEmpty) ...[
                            const Text(
                              'Excluded Services',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: EventFlexTheme.errorRed,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...quote.excludedServices.map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('• $s'),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          _ConfirmDetail(
                            label: 'Payment Terms',
                            value: quote.paymentTerms,
                          ),
                          _ConfirmDetail(
                            label: 'Cancellation Terms',
                            value: quote.cancellationTerms,
                          ),
                          _ConfirmDetail(
                            label: 'Additional Conditions',
                            value: quote.additionalConditions,
                          ),
                        ],
                      ),
                    ),
                    if (canDecide) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: 'Reject',
                              color: EventFlexTheme.errorRed,
                              icon: Icons.close_rounded,
                              onPressed: () => _handleReject(context, quote),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PrimaryButton(
                              label: 'Accept Quotation',
                              backgroundColor: EventFlexTheme.successGreen,
                              icon: Icons.check_rounded,
                              onPressed: () => _handleAccept(context, quote),
                            ),
                          ),
                        ],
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

class _ConfirmDetail extends StatelessWidget {
  const _ConfirmDetail({required this.label, required this.value});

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
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }
}

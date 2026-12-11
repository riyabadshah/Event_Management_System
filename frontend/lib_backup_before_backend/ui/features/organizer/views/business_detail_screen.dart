import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/features/organizer/views/messages_tab.dart';
import 'package:frontend/ui/features/organizer/views/request_quotation_screen.dart';

/// Detailed profile of a Service Owner business, clearly labelling demo items
/// and preserving discovery search/filter state on back navigation.
class BusinessDetailScreen extends StatelessWidget {
  const BusinessDetailScreen({
    super.key,
    required this.businessId,
    this.preselectedEventId,
    this.preselectedRequirementId,
  });

  final String businessId;
  final String? preselectedEventId;
  final String? preselectedRequirementId;

  @override
  Widget build(BuildContext context) {
    final scope = EventFlexScope.of(context);
    final orgVm = scope.organizerViewModel;
    final biz = orgVm.findBusinessById(businessId);

    if (biz == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Business Profile')),
        body: const EmptyStateView(
          icon: Icons.storefront_outlined,
          title: 'Business details unavailable',
          subtitle:
              'This business listing could not be found in the current demo directory.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Business Profile'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              children: [
                if (biz.isDemoData) ...[
                  const DemoModeBanner(
                    title: 'Demo Business Profile',
                    description:
                        'All business details, portfolio items, starting prices, and reviews shown here are sample demo data.',
                  ),
                  const SizedBox(height: 14),
                ],
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: EventFlexTheme.accentBlueLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              biz.primaryCategory.icon,
                              color: EventFlexTheme.accentBlue,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  biz.businessName,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Owner: ${biz.ownerName} • ${biz.primaryCategory.label}',
                                  style: const TextStyle(
                                    color: EventFlexTheme.primaryPurple,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${biz.location} • ${biz.yearsExperience} years experience',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        biz.aboutBusiness,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Divider(height: 24),
                      Wrap(
                        spacing: 16,
                        runSpacing: 10,
                        children: [
                          if (biz.startingPriceInr != null)
                            _MetaPill(
                              icon: Icons.currency_rupee_rounded,
                              label:
                                  'Starting at ${AppFormatters.currency(biz.startingPriceInr!)} (Demo)',
                            ),
                          if (biz.demoRating != null)
                            _MetaPill(
                              icon: Icons.star_rounded,
                              label:
                                  '${biz.demoRating!.toStringAsFixed(1)} (${biz.demoReviewCount} demo reviews)',
                            ),
                          _MetaPill(
                            icon: Icons.lock_outline_rounded,
                            label: biz.contactSummary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Services',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      ...biz.servicesOffered.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: EventFlexTheme.successGreen,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (biz.portfolioHighlights.isNotEmpty) ...[
                  SurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Portfolio Highlights (Demo)',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: biz.portfolioHighlights
                              .map(
                                (item) => Container(
                                  width: 210,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: EventFlexTheme.scaffoldBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: EventFlexTheme.borderSubtle,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.photo_library_outlined,
                                        color: EventFlexTheme.primaryPurple,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Demo Reviews',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      if (biz.demoReviews.isEmpty)
                        const Text(
                          'No demo reviews recorded for this listing yet.',
                        )
                      else
                        ...biz.demoReviews.map(
                          (rev) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: EventFlexTheme.scaffoldBackground,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${rev.reviewerName} • ${rev.eventType}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${rev.rating.toStringAsFixed(1)} ★',
                                        style: const TextStyle(
                                          color: EventFlexTheme.warningAmber,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    rev.comment,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Message Owner',
                        icon: Icons.chat_bubble_outline_rounded,
                        onPressed: () {
                          final organizerId =
                              scope.authViewModel.currentUser?.id ??
                                  'org-demo-1';
                          final eventName = preselectedEventId != null
                              ? (orgVm
                                      .findEventById(preselectedEventId!)
                                      ?.name ??
                                  'Event Inquiry')
                              : 'General Event Inquiry';
                          final thread = orgVm.startOrOpenConversation(
                            organizerId: organizerId,
                            business: biz,
                            eventName: eventName,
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Request Quotation',
                        icon: Icons.request_quote_outlined,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RequestQuotationScreen(
                                businessId: biz.id,
                                preselectedEventId: preselectedEventId,
                                preselectedRequirementId:
                                    preselectedRequirementId,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: EventFlexTheme.primaryPurple),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              color: EventFlexTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

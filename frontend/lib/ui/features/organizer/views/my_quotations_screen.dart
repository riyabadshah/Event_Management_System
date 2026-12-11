import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/discover_businesses_screen.dart';
import 'package:frontend/ui/features/organizer/views/quotation_detail_screen.dart';

enum _QuotationFilter {
  all('All'),
  pending('Pending'),
  received('Received'),
  accepted('Accepted'),
  rejected('Rejected'),
  expired('Expired');

  const _QuotationFilter(this.label);
  final String label;
}

/// Quotation management screen with status filters and detailed inspection.
class MyQuotationsScreen extends StatefulWidget {
  const MyQuotationsScreen({super.key});

  @override
  State<MyQuotationsScreen> createState() => _MyQuotationsScreenState();
}

class _MyQuotationsScreenState extends State<MyQuotationsScreen> {
  _QuotationFilter _filter = _QuotationFilter.all;

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Quotations'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DiscoverBusinessesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Request Quote'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: orgVm,
          builder: (context, _) {
            final filtered = orgVm.quotations.where((q) {
              return switch (_filter) {
                _QuotationFilter.all => true,
                _QuotationFilter.pending => q.status == QuotationStatus.pending,
                _QuotationFilter.received =>
                  q.status == QuotationStatus.received && !q.isExpired,
                _QuotationFilter.accepted =>
                  q.status == QuotationStatus.accepted,
                _QuotationFilter.rejected =>
                  q.status == QuotationStatus.rejected,
                _QuotationFilter.expired => q.isExpired,
              };
            }).toList();

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  children: [
                    SizedBox(
                      height: 46,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 4,
                        ),
                        itemCount: _QuotationFilter.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final f = _QuotationFilter.values[index];
                          return ChoiceChip(
                            label: Text(f.label),
                            selected: _filter == f,
                            selectedColor: EventFlexTheme.primaryPurpleLight,
                            onSelected: (_) => setState(() => _filter = f),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? EmptyStateView(
                              icon: Icons.request_quote_outlined,
                              title: 'No quotations in this view',
                              subtitle:
                                  'Browse service businesses to request new quotations for your event requirements.',
                              actionLabel: 'Discover Businesses',
                              onAction: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const DiscoverBusinessesScreen(),
                                  ),
                                );
                              },
                            )
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(18, 10, 18, 24),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final q = filtered[index];
                                final effectiveStatus = q.isExpired &&
                                        q.status == QuotationStatus.received
                                    ? QuotationStatus.expired
                                    : q.status;

                                return SurfaceCard(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => QuotationDetailScreen(
                                          quotationId: q.id,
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
                                              q.businessName,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                          ),
                                          StatusBadge.quotation(
                                              effectiveStatus),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${q.eventName} • ${q.category.label}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Text(
                                            q.quotedPriceInr != null
                                                ? AppFormatters.currency(
                                                    q.quotedPriceInr!)
                                                : 'Awaiting quote',
                                            style: const TextStyle(
                                              color:
                                                  EventFlexTheme.primaryPurple,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            'Proposed ${AppFormatters.shortDate(q.proposalDate)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Schedule: ${q.proposedSchedule}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      Text(
                                        'Team: ${q.proposedTeamSize}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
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
            );
          },
        ),
      ),
    );
  }
}

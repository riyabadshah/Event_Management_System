import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/features/organizer/view_models/organizer_view_model.dart';
import 'package:frontend/ui/features/organizer/views/business_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/request_quotation_screen.dart';

/// Service Discovery screen where organizers search, filter, and sort
/// Service Owner businesses while preserving filter state across profile visits.
class DiscoverBusinessesScreen extends StatefulWidget {
  const DiscoverBusinessesScreen({
    super.key,
    this.preselectedEventId,
    this.preselectedRequirementId,
  });

  final String? preselectedEventId;
  final String? preselectedRequirementId;

  @override
  State<DiscoverBusinessesScreen> createState() =>
      _DiscoverBusinessesScreenState();
}

class _DiscoverBusinessesScreenState extends State<DiscoverBusinessesScreen> {
  late final TextEditingController _searchCtrl;
  late final TextEditingController _locationCtrl;
  bool _initializedControllers = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedControllers) {
      final orgVm = EventFlexScope.of(context).organizerViewModel;
      _searchCtrl = TextEditingController(text: orgVm.discoverSearchQuery);
      _locationCtrl = TextEditingController(text: orgVm.discoverLocationQuery);
      _initializedControllers = true;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = EventFlexScope.of(context);
    final orgVm = scope.organizerViewModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Service Businesses'),
        actions: [
          TextButton(
            onPressed: () {
              _searchCtrl.clear();
              _locationCtrl.clear();
              orgVm.resetDiscoverFilters();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: orgVm,
          builder: (context, _) {
            if (orgVm.isLoading && orgVm.businesses.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (orgVm.errorMessage != null && orgVm.businesses.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ErrorBanner(message: orgVm.errorMessage!),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: 'Retry',
                        expand: false,
                        onPressed: () => orgVm.initialize(
                          organizerId:
                              scope.authViewModel.currentUser?.id ?? 'org-demo-1',
                          forceRefresh: true,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final businesses = orgVm.filteredBusinesses;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const DemoModeBanner(
                            title: 'Demo Business Directory',
                            description:
                                'Listings, sample ratings, and starting prices below are clearly marked demo data for exploring Role 1 workflows.',
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (v) => orgVm.setDiscoverFilters(
                                    searchQuery: v,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search business or service...',
                                    prefixIcon: const Icon(Icons.search_rounded),
                                    suffixIcon: _searchCtrl.text.isNotEmpty
                                        ? IconButton(
                                            onPressed: () {
                                              _searchCtrl.clear();
                                              orgVm.setDiscoverFilters(
                                                searchQuery: '',
                                              );
                                            },
                                            icon: const Icon(Icons.close_rounded),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _locationCtrl,
                                  onChanged: (v) => orgVm.setDiscoverFilters(
                                    locationQuery: v,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Location / city',
                                    prefixIcon: Icon(
                                      Icons.location_on_outlined,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 38,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                ChoiceChip(
                                  label: const Text('All Categories'),
                                  selected:
                                      orgVm.discoverCategoryFilter == null,
                                  selectedColor:
                                      EventFlexTheme.primaryPurpleLight,
                                  onSelected: (_) => orgVm.setDiscoverFilters(
                                    clearCategory: true,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ...ServiceCategory.values.map((cat) {
                                  final selected =
                                      orgVm.discoverCategoryFilter == cat;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(cat.label),
                                      selected: selected,
                                      selectedColor:
                                          EventFlexTheme.primaryPurpleLight,
                                      onSelected: (_) =>
                                          orgVm.setDiscoverFilters(
                                        category: cat,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<BudgetFilterRange>(
                                  initialValue: orgVm.discoverBudgetRange,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Budget range',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                  items: BudgetFilterRange.values
                                      .map(
                                        (b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(
                                            b.label,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      orgVm.setDiscoverFilters(
                                        budgetRange: val,
                                      );
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<BusinessSortOption>(
                                  initialValue: orgVm.discoverSortOption,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Sort by',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                  items: BusinessSortOption.values
                                      .map(
                                        (s) => DropdownMenuItem(
                                          value: s,
                                          child: Text(
                                            s.label,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      orgVm.setDiscoverFilters(sortOption: val);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: businesses.isEmpty
                          ? EmptyStateView(
                              icon: Icons.storefront_outlined,
                              title: 'No businesses match your filters',
                              subtitle:
                                  'Try clearing the location, budget, or category filter to see more Service Owners.',
                              actionLabel: 'Reset Filters',
                              onAction: () {
                                _searchCtrl.clear();
                                _locationCtrl.clear();
                                orgVm.resetDiscoverFilters();
                              },
                            )
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(18, 6, 18, 24),
                              itemCount: businesses.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final biz = businesses[index];
                                return SurfaceCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              color: EventFlexTheme
                                                  .accentBlueLight,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              biz.primaryCategory.icon,
                                              color: EventFlexTheme.accentBlue,
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        biz.businessName,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleMedium,
                                                      ),
                                                    ),
                                                    if (biz.isDemoData)
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 8,
                                                          vertical: 3,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: EventFlexTheme
                                                              .scaffoldBackground,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        child: const Text(
                                                          'Demo Data',
                                                          style: TextStyle(
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color:
                                                                EventFlexTheme
                                                                    .textMuted,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${biz.primaryCategory.label} • ${biz.location} • ${biz.yearsExperience} yrs exp',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        biz.shortDescription,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: biz.servicesOffered
                                            .take(3)
                                            .map(
                                              (s) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: EventFlexTheme
                                                      .scaffoldBackground,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  s,
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    color: EventFlexTheme
                                                        .textSecondary,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          if (biz.demoRating != null) ...[
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 16,
                                              color:
                                                  EventFlexTheme.warningAmber,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${biz.demoRating!.toStringAsFixed(1)} (${biz.demoReviewCount} demo reviews)',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                            const SizedBox(width: 12),
                                          ],
                                          if (biz.startingPriceInr != null)
                                            Text(
                                              'From ${AppFormatters.currency(biz.startingPriceInr!)}',
                                              style: const TextStyle(
                                                color: EventFlexTheme
                                                    .primaryPurple,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: SecondaryButton(
                                              label: 'View Profile',
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        BusinessDetailScreen(
                                                      businessId: biz.id,
                                                      preselectedEventId: widget
                                                          .preselectedEventId,
                                                      preselectedRequirementId:
                                                          widget
                                                              .preselectedRequirementId,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: PrimaryButton(
                                              label: 'Request Quotation',
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        RequestQuotationScreen(
                                                      businessId: biz.id,
                                                      preselectedEventId: widget
                                                          .preselectedEventId,
                                                      preselectedRequirementId:
                                                          widget
                                                              .preselectedRequirementId,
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

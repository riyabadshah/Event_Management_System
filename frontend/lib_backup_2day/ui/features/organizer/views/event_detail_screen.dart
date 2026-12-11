import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/utils/validators.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/core/widgets/status_badge.dart';
import 'package:frontend/ui/features/organizer/views/booking_detail_screen.dart';
import 'package:frontend/ui/features/organizer/views/create_event_screen.dart';
import 'package:frontend/ui/features/organizer/views/discover_businesses_screen.dart';
import 'package:frontend/ui/features/organizer/views/quotation_detail_screen.dart';

/// Detailed view of a single Event including venue, budget, service requirements
/// management, related quotations, and related bookings.
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _showRequirementDialog(
    BuildContext context,
    EventModel event, {
    ServiceRequirement? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    var selectedCategory = existing?.category ?? ServiceCategory.catering;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final summaryCtrl =
        TextEditingController(text: existing?.requirementsSummary ?? '');
    final qtyCtrl =
        TextEditingController(text: existing?.quantityOrTeamSize ?? '');
    final budgetCtrl = TextEditingController(
      text: existing?.serviceBudget != null
          ? '${existing!.serviceBudget!.round()}'
          : '',
    );
    final notesCtrl =
        TextEditingController(text: existing?.specialInstructions ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: EventFlexTheme.surfaceWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                existing == null
                    ? 'Add Service Requirement'
                    : 'Edit Service Requirement',
              ),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<ServiceCategory>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Service category',
                          ),
                          items: ServiceCategory.values
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c.label),
                                ),
                              )
                              .toList(),
                          onChanged: existing == null
                              ? (val) {
                                  if (val != null) {
                                    setDialogState(
                                        () => selectedCategory = val);
                                  }
                                }
                              : null,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: titleCtrl,
                          label: 'Requirement title *',
                          hint: 'e.g. Wedding stage & floral decoration',
                          validator: (v) =>
                              AppValidators.requiredField(v, label: 'Title'),
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: summaryCtrl,
                          label: 'Requirement details *',
                          hint: 'Describe scope, guest count, deliverables',
                          maxLines: 2,
                          validator: (v) => AppValidators.requiredField(
                            v,
                            label: 'Requirement details',
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: qtyCtrl,
                          label: 'Quantity or team size',
                          hint: 'e.g. 100 guests / 4 staff',
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: budgetCtrl,
                          label: 'Service budget (₹, optional)',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: notesCtrl,
                          label: 'Special instructions',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: EventFlexTheme.primaryPurple,
                  ),
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final orgVm =
                        EventFlexScope.of(context).organizerViewModel;
                    final parsedBudget = double.tryParse(
                      budgetCtrl.text.trim().replaceAll(',', ''),
                    );
                    if (existing == null) {
                      orgVm.addRequirement(
                        eventId: event.id,
                        category: selectedCategory,
                        title: titleCtrl.text,
                        requirementsSummary: summaryCtrl.text,
                        quantityOrTeamSize: qtyCtrl.text,
                        serviceBudget: parsedBudget,
                        specialInstructions: notesCtrl.text,
                      );
                    } else {
                      orgVm.updateRequirement(
                        eventId: event.id,
                        updatedRequirement: existing.copyWith(
                          title: titleCtrl.text.trim(),
                          requirementsSummary: summaryCtrl.text.trim(),
                          quantityOrTeamSize: qtyCtrl.text.trim(),
                          serviceBudget: parsedBudget,
                          specialInstructions: notesCtrl.text.trim(),
                        ),
                      );
                    }
                    Navigator.of(ctx).pop();
                  },
                  child: Text(existing == null ? 'Add Service' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    summaryCtrl.dispose();
    qtyCtrl.dispose();
    budgetCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    return ListenableBuilder(
      listenable: orgVm,
      builder: (context, _) {
        final event = orgVm.findEventById(eventId);
        if (event == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Event Details')),
            body: const EmptyStateView(
              icon: Icons.event_busy_rounded,
              title: 'Event not found',
              subtitle: 'This event may have been removed in the demo session.',
            ),
          );
        }

        final relatedQuotes = orgVm.quotationsForEvent(event.id);
        final relatedBookings = orgVm.bookingsForEvent(event.id);
        final hasConfirmedBookings = orgVm.eventHasConfirmedBookings(event.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Event Details'),
            actions: [
              if (event.status == EventStatus.upcoming)
                IconButton(
                  tooltip: 'Edit event',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    if (hasConfirmedBookings) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Core event dates/venue cannot be freely changed while confirmed bookings exist. Manage individual requirements below.',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CreateEventScreen(existingEvent: event),
                      ),
                    );
                  },
                ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                  children: [
                    SurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: EventFlexTheme.primaryPurpleLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  event.category.icon,
                                  color: EventFlexTheme.primaryPurple,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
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
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            event.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const Divider(height: 24),
                          _InfoLine(
                            icon: Icons.schedule_rounded,
                            text:
                                '${AppFormatters.timeOfDay(event.startDateTime)} – ${AppFormatters.timeOfDay(event.endDateTime)}',
                          ),
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.location_on_outlined,
                            text:
                                '${event.venue.name} • ${event.venue.fullAddress}',
                          ),
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.groups_outlined,
                            text: '${event.guestCount} expected guests',
                          ),
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.currency_rupee_rounded,
                            text:
                                'Budget: ${AppFormatters.currencyRange(event.minBudgetInr, event.maxBudgetInr)}',
                          ),
                          if (event.additionalNotes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _InfoLine(
                              icon: Icons.notes_rounded,
                              text: 'Notes: ${event.additionalNotes}',
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Service Requirements Header
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Service Requirements (${event.requirements.length})',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        if (event.status == EventStatus.upcoming)
                          TextButton.icon(
                            onPressed: () =>
                                _showRequirementDialog(context, event),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add Service'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (event.requirements.isEmpty)
                      SurfaceCard(
                        child: EmptyStateView(
                          icon: Icons.checklist_rounded,
                          title: 'No service requirements yet',
                          subtitle:
                              'Add catering, decoration, photography, or other services you need.',
                          actionLabel: 'Add Service Requirement',
                          onAction: () =>
                              _showRequirementDialog(context, event),
                        ),
                      )
                    else
                      ...event.requirements.map((req) {
                        final reqQuotes =
                            orgVm.quotationsForRequirement(req.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      req.category.icon,
                                      size: 20,
                                      color: EventFlexTheme.primaryPurple,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${req.category.label}: ${req.title}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    StatusBadge.requirement(req.status),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  req.requirementsSummary,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 14,
                                  runSpacing: 4,
                                  children: [
                                    if (req.quantityOrTeamSize.isNotEmpty)
                                      Text(
                                        'Scope: ${req.quantityOrTeamSize}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    if (req.serviceBudget != null)
                                      Text(
                                        'Target: ${AppFormatters.currency(req.serviceBudget!)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    Text(
                                      '${reqQuotes.length} quotation(s)',
                                      style: const TextStyle(
                                        color: EventFlexTheme.primaryPurple,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                if (req.specialInstructions.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Note: ${req.specialInstructions}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (!req.status.isLocked &&
                                        event.status == EventStatus.upcoming)
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _showRequirementDialog(
                                          context,
                                          event,
                                          existing: req,
                                        ),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 16,
                                        ),
                                        label: const Text('Edit'),
                                      ),
                                    if (req.status !=
                                            RequirementStatus.bookingConfirmed &&
                                        req.status !=
                                            RequirementStatus.cancelled)
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              EventFlexTheme.accentBlue,
                                        ),
                                        onPressed: () {
                                          orgVm.setDiscoverFilters(
                                            category: req.category,
                                          );
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  DiscoverBusinessesScreen(
                                                preselectedEventId: event.id,
                                                preselectedRequirementId:
                                                    req.id,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.search_rounded,
                                          size: 16,
                                        ),
                                        label: const Text('Find Businesses'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                    const SizedBox(height: 18),

                    // Related Quotations
                    Text(
                      'Related Quotations (${relatedQuotes.length})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (relatedQuotes.isEmpty)
                      const SurfaceCard(
                        child: Text(
                          'No quotations yet for this event. Tap "Find Businesses" on any service requirement to request quotes.',
                        ),
                      )
                    else
                      ...relatedQuotes.map(
                        (q) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SurfaceCard(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      QuotationDetailScreen(quotationId: q.id),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        q.businessName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      Text(
                                        '${q.category.label} • ${q.quotedPriceInr != null ? AppFormatters.currency(q.quotedPriceInr!) : 'Awaiting price'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge.quotation(q.status),
                              ],
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 18),

                    // Related Bookings
                    Text(
                      'Related Bookings (${relatedBookings.length})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (relatedBookings.isEmpty)
                      const SurfaceCard(
                        child: Text(
                          'No confirmed bookings for this event yet.',
                        ),
                      )
                    else
                      ...relatedBookings.map(
                        (b) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SurfaceCard(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      BookingDetailScreen(bookingId: b.id),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.businessName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      Text(
                                        '${b.bookingReference} • ${b.category.label} • ${AppFormatters.currency(b.agreedAmountInr)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge.booking(b.status),
                              ],
                            ),
                          ),
                        ),
                      ),

                    if (event.status == EventStatus.upcoming) ...[
                      const SizedBox(height: 20),
                      SecondaryButton(
                        label: 'Discover More Service Businesses',
                        icon: Icons.storefront_outlined,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DiscoverBusinessesScreen(
                                preselectedEventId: event.id,
                              ),
                            ),
                          );
                        },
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

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: EventFlexTheme.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: EventFlexTheme.textSecondary,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/utils/validators.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/features/organizer/views/create_event_screen.dart';
import 'package:frontend/ui/features/organizer/views/my_quotations_screen.dart';

/// Request a Quotation screen linking Event, Service Requirement, and Service Business,
/// with a pre-submission Review screen.
class RequestQuotationScreen extends StatefulWidget {
  const RequestQuotationScreen({
    super.key,
    required this.businessId,
    this.preselectedEventId,
    this.preselectedRequirementId,
  });

  final String businessId;
  final String? preselectedEventId;
  final String? preselectedRequirementId;

  @override
  State<RequestQuotationScreen> createState() => _RequestQuotationScreenState();
}

class _RequestQuotationScreenState extends State<RequestQuotationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController();
  final _teamSizeCtrl = TextEditingController();
  final _minBudgetCtrl = TextEditingController();
  final _maxBudgetCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();

  String? _selectedEventId;
  String? _selectedRequirementId;
  DateTime _requiredDateTime = DateTime.now().add(const Duration(days: 14));
  bool _simulateImmediateQuote = true;
  bool _isReviewStep = false;
  bool _isSubmitting = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final orgVm = EventFlexScope.of(context).organizerViewModel;
    final upcoming = orgVm.events
        .where((e) => e.status == EventStatus.upcoming)
        .toList();

    EventModel? initialEvent;
    if (widget.preselectedEventId != null) {
      initialEvent = orgVm.findEventById(widget.preselectedEventId!);
    }
    initialEvent ??= upcoming.isNotEmpty ? upcoming.first : null;

    if (initialEvent != null) {
      _selectedEventId = initialEvent.id;
      _syncFromEvent(initialEvent, preferredReqId: widget.preselectedRequirementId);
    }
  }

  void _syncFromEvent(EventModel event, {String? preferredReqId}) {
    _requiredDateTime = event.startDateTime;
    _locationCtrl.text = event.venue.shortLocation;
    _guestsCtrl.text = '${event.guestCount}';

    final availableReqs = event.requirements
        .where((r) => !r.status.isLocked)
        .toList();
    ServiceRequirement? chosen;
    if (preferredReqId != null) {
      for (final r in availableReqs) {
        if (r.id == preferredReqId) {
          chosen = r;
          break;
        }
      }
    }
    chosen ??= availableReqs.isNotEmpty ? availableReqs.first : null;
    if (chosen != null) {
      _selectedRequirementId = chosen.id;
      _syncFromRequirement(chosen, event);
    } else {
      _selectedRequirementId = null;
      _minBudgetCtrl.text = '${(event.minBudgetInr * 0.3).round()}';
      _maxBudgetCtrl.text = '${(event.maxBudgetInr * 0.35).round()}';
    }
  }

  void _syncFromRequirement(ServiceRequirement req, EventModel event) {
    _teamSizeCtrl.text = req.quantityOrTeamSize;
    _descriptionCtrl.text = req.requirementsSummary;
    _instructionsCtrl.text = req.specialInstructions;
    final target = req.serviceBudget ?? (event.maxBudgetInr * 0.3);
    _minBudgetCtrl.text = '${(target * 0.85).round()}';
    _maxBudgetCtrl.text = '${target.round()}';
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _guestsCtrl.dispose();
    _teamSizeCtrl.dispose();
    _minBudgetCtrl.dispose();
    _maxBudgetCtrl.dispose();
    _descriptionCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final scope = EventFlexScope.of(context);
    final orgVm = scope.organizerViewModel;
    final biz = orgVm.findBusinessById(widget.businessId);
    final event =
        _selectedEventId != null ? orgVm.findEventById(_selectedEventId!) : null;

    if (biz == null || event == null || _selectedRequirementId == null) return;
    final req = event.requirements.firstWhere(
      (r) => r.id == _selectedRequirementId,
    );

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final minBudget =
        double.parse(_minBudgetCtrl.text.trim().replaceAll(',', ''));
    final maxBudget =
        double.parse(_maxBudgetCtrl.text.trim().replaceAll(',', ''));

    orgVm.submitQuotationRequest(
      organizerId: scope.authViewModel.currentUser?.id ?? 'org-demo-1',
      event: event,
      requirement: req,
      business: biz,
      requiredDateTime: _requiredDateTime,
      eventLocation: _locationCtrl.text.trim(),
      expectedGuestCount: int.parse(_guestsCtrl.text.trim()),
      requiredTeamSize: _teamSizeCtrl.text.trim(),
      minBudgetInr: minBudget,
      maxBudgetInr: maxBudget,
      serviceDescription: _descriptionCtrl.text.trim(),
      specialInstructions: _instructionsCtrl.text.trim(),
      simulateImmediateDemoQuote: _simulateImmediateQuote,
    );

    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _simulateImmediateQuote
              ? 'Quotation request sent & demo proposal received!'
              : 'Quotation request sent to ${biz.businessName}.',
        ),
        backgroundColor: EventFlexTheme.successGreen,
      ),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const MyQuotationsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;
    final biz = orgVm.findBusinessById(widget.businessId);
    final upcomingEvents = orgVm.events
        .where((e) => e.status == EventStatus.upcoming)
        .toList();

    if (biz == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Request Quotation')),
        body: const EmptyStateView(
          icon: Icons.storefront_outlined,
          title: 'Business unavailable',
          subtitle: 'Could not load the selected business.',
        ),
      );
    }

    if (upcomingEvents.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Request Quotation')),
        body: EmptyStateView(
          icon: Icons.event_note_outlined,
          title: 'Create an upcoming event first',
          subtitle:
              'Quotation requests must be linked to one of your upcoming events and service requirements.',
          actionLabel: 'Create New Event',
          onAction: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const CreateEventScreen(),
              ),
            );
          },
        ),
      );
    }

    final selectedEvent =
        orgVm.findEventById(_selectedEventId ?? upcomingEvents.first.id) ??
            upcomingEvents.first;
    final openReqs =
        selectedEvent.requirements.where((r) => !r.status.isLocked).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isReviewStep ? 'Review Quotation Request' : 'Request Quotation',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: _isReviewStep
                ? _buildReview(selectedEvent, openReqs, biz.businessName)
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                      children: [
                        SurfaceCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(
                                biz.primaryCategory.icon,
                                color: EventFlexTheme.accentBlue,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      biz.businessName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'Owner: ${biz.ownerName} • ${biz.location}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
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
                              DropdownButtonFormField<String>(
                                initialValue: selectedEvent.id,
                                decoration: const InputDecoration(
                                  labelText: 'Select Event *',
                                ),
                                items: upcomingEvents
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e.id,
                                        child: Text(
                                          e.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val == null) return;
                                  final evt = orgVm.findEventById(val);
                                  if (evt != null) {
                                    setState(() {
                                      _selectedEventId = evt.id;
                                      _syncFromEvent(evt);
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 14),
                              if (openReqs.isEmpty)
                                const ErrorBanner(
                                  message:
                                      'All requirements for this event are already booked or cancelled. Add a new service requirement on the Event Details page first.',
                                )
                              else
                                DropdownButtonFormField<String>(
                                  initialValue: openReqs.any(
                                          (r) => r.id == _selectedRequirementId)
                                      ? _selectedRequirementId
                                      : openReqs.first.id,
                                  decoration: const InputDecoration(
                                    labelText: 'Service Requirement *',
                                  ),
                                  items: openReqs
                                      .map(
                                        (r) => DropdownMenuItem(
                                          value: r.id,
                                          child: Text(
                                            '${r.category.label}: ${r.title}',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val == null) return;
                                    final req = openReqs.firstWhere(
                                      (r) => r.id == val,
                                    );
                                    setState(() {
                                      _selectedRequirementId = req.id;
                                      _syncFromRequirement(req, selectedEvent);
                                    });
                                  },
                                ),
                              const SizedBox(height: 14),
                              InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Required service date & time',
                                  prefixIcon: Icon(Icons.event_rounded),
                                ),
                                child: Text(
                                  AppFormatters.dateTime(_requiredDateTime),
                                ),
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _locationCtrl,
                                label: 'Event location *',
                                validator: (v) => AppValidators.requiredField(
                                  v,
                                  label: 'Event location',
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _guestsCtrl,
                                      label: 'Expected guests *',
                                      keyboardType: TextInputType.number,
                                      validator: (v) =>
                                          AppValidators.positiveInt(
                                        v,
                                        label: 'Guests',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _teamSizeCtrl,
                                      label: 'Required team size',
                                      hint: 'e.g. 6 crew',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _minBudgetCtrl,
                                      label: 'Min budget (₹) *',
                                      keyboardType: TextInputType.number,
                                      validator: (v) =>
                                          AppValidators.positiveAmount(
                                        v,
                                        label: 'Min budget',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _maxBudgetCtrl,
                                      label: 'Max budget (₹) *',
                                      keyboardType: TextInputType.number,
                                      validator: (v) {
                                        final base =
                                            AppValidators.positiveAmount(
                                          v,
                                          label: 'Max budget',
                                        );
                                        if (base != null) return base;
                                        final minVal = double.tryParse(
                                          _minBudgetCtrl.text
                                              .trim()
                                              .replaceAll(',', ''),
                                        );
                                        final maxVal = double.tryParse(
                                          v!.trim().replaceAll(',', ''),
                                        );
                                        if (minVal != null &&
                                            maxVal != null &&
                                            maxVal < minVal) {
                                          return 'Must be >= min.';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _descriptionCtrl,
                                label: 'Service description *',
                                maxLines: 3,
                                validator: (v) => AppValidators.requiredField(
                                  v,
                                  label: 'Service description',
                                ),
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _instructionsCtrl,
                                label: 'Special instructions (optional)',
                                maxLines: 2,
                              ),
                              const SizedBox(height: 10),
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'Simulate instant demo quote response',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Turn off to keep request in Pending status awaiting Service Owner reply.',
                                  style: TextStyle(fontSize: 12),
                                ),
                                activeTrackColor: EventFlexTheme.primaryPurple,
                                value: _simulateImmediateQuote,
                                onChanged: (v) => setState(
                                  () => _simulateImmediateQuote = v,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Review Request',
                          onPressed: openReqs.isEmpty
                              ? null
                              : () {
                                  if (_formKey.currentState?.validate() ??
                                      false) {
                                    setState(() => _isReviewStep = true);
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildReview(
    EventModel event,
    List<ServiceRequirement> openReqs,
    String businessName,
  ) {
    final req = openReqs.firstWhere(
      (r) => r.id == _selectedRequirementId,
      orElse: () => openReqs.first,
    );
    final minBudget =
        double.tryParse(_minBudgetCtrl.text.trim().replaceAll(',', '')) ?? 0;
    final maxBudget =
        double.tryParse(_maxBudgetCtrl.text.trim().replaceAll(',', '')) ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        SurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quotation Request Summary',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _RowItem(label: 'Service Business', value: businessName),
              _RowItem(label: 'Event', value: event.name),
              _RowItem(
                label: 'Service Requirement',
                value: '${req.category.label}: ${req.title}',
              ),
              _RowItem(
                label: 'Date & Time',
                value: AppFormatters.dateTime(_requiredDateTime),
              ),
              _RowItem(label: 'Location', value: _locationCtrl.text.trim()),
              _RowItem(label: 'Guests', value: _guestsCtrl.text.trim()),
              if (_teamSizeCtrl.text.trim().isNotEmpty)
                _RowItem(
                  label: 'Team Size',
                  value: _teamSizeCtrl.text.trim(),
                ),
              _RowItem(
                label: 'Budget Range',
                value: AppFormatters.currencyRange(minBudget, maxBudget),
              ),
              _RowItem(
                label: 'Description',
                value: _descriptionCtrl.text.trim(),
              ),
              if (_instructionsCtrl.text.trim().isNotEmpty)
                _RowItem(
                  label: 'Special Instructions',
                  value: _instructionsCtrl.text.trim(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Edit Request',
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() => _isReviewStep = false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: 'Submit Request',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
          const SizedBox(height: 2),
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

import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/utils/validators.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/features/organizer/views/event_detail_screen.dart';

class _ServiceDraft {
  _ServiceDraft({
    required this.category,
    String? initialSummary,
    String? initialQty,
    String? initialBudget,
    String? initialInstructions,
  })  : summaryController = TextEditingController(text: initialSummary ?? ''),
        quantityController = TextEditingController(text: initialQty ?? ''),
        budgetController = TextEditingController(text: initialBudget ?? ''),
        instructionsController =
            TextEditingController(text: initialInstructions ?? '');

  final ServiceCategory category;
  final TextEditingController summaryController;
  final TextEditingController quantityController;
  final TextEditingController budgetController;
  final TextEditingController instructionsController;

  void dispose() {
    summaryController.dispose();
    quantityController.dispose();
    budgetController.dispose();
    instructionsController.dispose();
  }
}

/// Multi-section Create / Edit Event screen with validation, INR budget,
/// service requirement builder, and pre-submission Review step.
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key, this.existingEvent});

  final EventModel? existingEvent;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _venueNameController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pinController;
  late final TextEditingController _guestsController;
  late final TextEditingController _minBudgetController;
  late final TextEditingController _maxBudgetController;
  late final TextEditingController _notesController;

  late EventCategory _selectedCategory;
  late bool _isMultiDay;
  late DateTime _startDate;
  late DateTime _endDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;

  final Map<ServiceCategory, _ServiceDraft> _selectedServices = {};
  bool _hasAttemptedValidate = false;
  bool _isReviewStep = false;
  bool _isSubmitting = false;
  String? _dateTimeError;
  String? _serviceError;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEvent;
    final defaultStart = DateTime.now().add(const Duration(days: 14));

    _nameController = TextEditingController(text: existing?.name ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _venueNameController =
        TextEditingController(text: existing?.venue.name ?? '');
    _addressController =
        TextEditingController(text: existing?.venue.address ?? '');
    _cityController =
        TextEditingController(text: existing?.venue.city ?? 'Bengaluru');
    _stateController =
        TextEditingController(text: existing?.venue.state ?? 'Karnataka');
    _pinController =
        TextEditingController(text: existing?.venue.pinCode ?? '');
    _guestsController = TextEditingController(
      text: existing != null ? '${existing.guestCount}' : '',
    );
    _minBudgetController = TextEditingController(
      text: existing != null ? '${existing.minBudgetInr.round()}' : '',
    );
    _maxBudgetController = TextEditingController(
      text: existing != null ? '${existing.maxBudgetInr.round()}' : '',
    );
    _notesController =
        TextEditingController(text: existing?.additionalNotes ?? '');

    _selectedCategory = existing?.category ?? EventCategory.wedding;
    _isMultiDay = existing?.isMultiDay ?? false;
    _startDate = existing?.startDateTime ?? defaultStart;
    _endDate = existing?.endDateTime ?? defaultStart;
    _startTime = existing != null
        ? TimeOfDay.fromDateTime(existing.startDateTime)
        : const TimeOfDay(hour: 18, minute: 0);
    _endTime = existing != null
        ? TimeOfDay.fromDateTime(existing.endDateTime)
        : const TimeOfDay(hour: 22, minute: 30);

    if (existing != null) {
      for (final req in existing.requirements) {
        _selectedServices[req.category] = _ServiceDraft(
          category: req.category,
          initialSummary: req.requirementsSummary,
          initialQty: req.quantityOrTeamSize,
          initialBudget: req.serviceBudget != null
              ? '${req.serviceBudget!.round()}'
              : '',
          initialInstructions: req.specialInstructions,
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _venueNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    _guestsController.dispose();
    _minBudgetController.dispose();
    _maxBudgetController.dispose();
    _notesController.dispose();
    for (final draft in _selectedServices.values) {
      draft.dispose();
    }
    super.dispose();
  }

  DateTime get _combinedStart => DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
        _startTime.hour,
        _startTime.minute,
      );

  DateTime get _combinedEnd {
    final effectiveEndDate = _isMultiDay ? _endDate : _startDate;
    return DateTime(
      effectiveEndDate.year,
      effectiveEndDate.month,
      effectiveEndDate.day,
      _endTime.hour,
      _endTime.minute,
    );
  }

  void _toggleService(ServiceCategory cat) {
    setState(() {
      if (_selectedServices.containsKey(cat)) {
        _selectedServices[cat]?.dispose();
        _selectedServices.remove(cat);
      } else {
        _selectedServices[cat] = _ServiceDraft(category: cat);
      }
      _serviceError = null;
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 1095)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = picked;
      }
      _dateTimeError = null;
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? _startTime : _endTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
      _dateTimeError = null;
    });
  }

  bool _validateAllSections() {
    setState(() {
      _hasAttemptedValidate = true;
      _dateTimeError = null;
      _serviceError = null;
    });

    final formOk = _formKey.currentState?.validate() ?? false;
    var valid = formOk;

    if (!_combinedEnd.isAfter(_combinedStart)) {
      setState(() {
        _dateTimeError =
            'Event end date & time must be after the start date & time.';
      });
      valid = false;
    }

    if (_selectedServices.isEmpty) {
      setState(() {
        _serviceError = 'Select at least one required service for your event.';
      });
      valid = false;
    }

    return valid;
  }

  void _proceedToReview() {
    if (!_validateAllSections()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please resolve the highlighted validation errors.'),
          backgroundColor: EventFlexTheme.errorRed,
        ),
      );
      return;
    }
    setState(() => _isReviewStep = true);
  }

  Future<void> _submitEvent() async {
    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    final scope = EventFlexScope.of(context);
    final orgVm = scope.organizerViewModel;
    final organizerId = scope.authViewModel.currentUser?.id ?? 'org-demo-1';

    final minBudget =
        double.parse(_minBudgetController.text.trim().replaceAll(',', ''));
    final maxBudget =
        double.parse(_maxBudgetController.text.trim().replaceAll(',', ''));
    final guests = int.parse(_guestsController.text.trim());

    final venue = Venue(
      name: _venueNameController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pinCode: _pinController.text.trim(),
    );

    final requirements = _selectedServices.values.map((draft) {
      final parsedBudget = double.tryParse(
        draft.budgetController.text.trim().replaceAll(',', ''),
      );
      final existingReq = widget.existingEvent?.requirements
          .cast<ServiceRequirement?>()
          .firstWhere(
            (r) => r?.category == draft.category,
            orElse: () => null,
          );
      return ServiceRequirement(
        id: existingReq?.id ??
            'req-${draft.category.name}-${DateTime.now().microsecondsSinceEpoch}',
        eventId: widget.existingEvent?.id ?? '',
        category: draft.category,
        title: '${draft.category.label} Requirement',
        requirementsSummary: draft.summaryController.text.trim().isEmpty
            ? '${draft.category.label} service for $guests guests'
            : draft.summaryController.text.trim(),
        quantityOrTeamSize: draft.quantityController.text.trim(),
        serviceBudget: parsedBudget,
        specialInstructions: draft.instructionsController.text.trim(),
        status: existingReq?.status ?? RequirementStatus.posted,
      );
    }).toList();

    if (_isEditing) {
      final updated = widget.existingEvent!.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        startDateTime: _combinedStart,
        endDateTime: _combinedEnd,
        isMultiDay: _isMultiDay,
        venue: venue,
        guestCount: guests,
        minBudgetInr: minBudget,
        maxBudgetInr: maxBudget,
        additionalNotes: _notesController.text.trim(),
        requirements: requirements,
      );
      orgVm.updateEvent(updated);
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event updated in local demo repository.'),
          backgroundColor: EventFlexTheme.successGreen,
        ),
      );
      Navigator.of(context).pop();
      return;
    }

    final created = orgVm.createEvent(
      organizerId: organizerId,
      name: _nameController.text,
      category: _selectedCategory,
      description: _descriptionController.text,
      startDateTime: _combinedStart,
      endDateTime: _combinedEnd,
      isMultiDay: _isMultiDay,
      venue: venue,
      guestCount: guests,
      minBudgetInr: minBudget,
      maxBudgetInr: maxBudget,
      additionalNotes: _notesController.text,
      requirements: requirements,
    );

    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${created.name}" created (demo local storage).'),
        backgroundColor: EventFlexTheme.successGreen,
      ),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EventDetailScreen(eventId: created.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isReviewStep
              ? 'Review Event Details'
              : (_isEditing ? 'Edit Event' : 'Create New Event'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _isReviewStep ? _buildReviewStep() : _buildFormStep(),
          ),
        ),
      ),
    );
  }

  Widget _buildFormStep() {
    return Form(
      key: _formKey,
      autovalidateMode: _hasAttemptedValidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          const DemoModeBanner(
            title: 'Local In-Memory Storage',
            description:
                'Events created here are stored in temporary demo memory and may not persist after restarting the app until a backend is connected.',
          ),
          const SizedBox(height: 16),

          // Section 1: Event Information
          _SectionCard(
            title: '1. Event Information',
            icon: Icons.event_note_rounded,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Event name *',
                hint: 'e.g. Rohan & Maya Wedding Reception',
                prefixIcon: Icons.title_rounded,
                validator: (v) =>
                    AppValidators.requiredField(v, label: 'Event name'),
              ),
              const SizedBox(height: 14),
              const Text(
                'Event category *',
                style: TextStyle(
                  color: EventFlexTheme.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: EventCategory.values.map((cat) {
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat.label),
                    avatar: Icon(
                      cat.icon,
                      size: 16,
                      color: selected
                          ? EventFlexTheme.primaryPurple
                          : EventFlexTheme.textMuted,
                    ),
                    selected: selected,
                    selectedColor: EventFlexTheme.primaryPurpleLight,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _descriptionController,
                label: 'Event description *',
                hint: 'Theme, flow, special highlights...',
                maxLines: 3,
                validator: (v) =>
                    AppValidators.requiredField(v, label: 'Description'),
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Multi-day event',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: EventFlexTheme.textPrimary,
                  ),
                ),
                subtitle: const Text(
                  'Enable if the event spans multiple calendar days',
                  style: TextStyle(fontSize: 12.5),
                ),
                activeTrackColor: EventFlexTheme.primaryPurple,
                value: _isMultiDay,
                onChanged: (v) => setState(() {
                  _isMultiDay = v;
                  if (v && _endDate.isBefore(_startDate)) {
                    _endDate = _startDate.add(const Duration(days: 1));
                  }
                  _dateTimeError = null;
                }),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _PickerTile(
                      label: _isMultiDay ? 'Start date *' : 'Event date *',
                      value: AppFormatters.shortDate(_startDate),
                      icon: Icons.calendar_today_rounded,
                      onTap: () => _pickDate(isStart: true),
                    ),
                  ),
                  if (_isMultiDay) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PickerTile(
                        label: 'End date *',
                        value: AppFormatters.shortDate(_endDate),
                        icon: Icons.event_rounded,
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _PickerTile(
                      label: 'Start time *',
                      value: _startTime.format(context),
                      icon: Icons.schedule_rounded,
                      onTap: () => _pickTime(isStart: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PickerTile(
                      label: 'End time *',
                      value: _endTime.format(context),
                      icon: Icons.schedule_outlined,
                      onTap: () => _pickTime(isStart: false),
                    ),
                  ),
                ],
              ),
              if (_dateTimeError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _dateTimeError!,
                  style: const TextStyle(
                    color: EventFlexTheme.errorRed,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Section 2: Venue Information
          _SectionCard(
            title: '2. Venue Information',
            icon: Icons.location_on_outlined,
            children: [
              AppTextField(
                controller: _venueNameController,
                label: 'Venue name *',
                hint: 'e.g. Orchid Heritage Convention Hall',
                prefixIcon: Icons.apartment_rounded,
                validator: (v) =>
                    AppValidators.requiredField(v, label: 'Venue name'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _addressController,
                label: 'Full address *',
                hint: 'Street, landmark, locality',
                prefixIcon: Icons.place_outlined,
                validator: (v) =>
                    AppValidators.requiredField(v, label: 'Full address'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _cityController,
                      label: 'City *',
                      hint: 'Bengaluru',
                      validator: (v) =>
                          AppValidators.requiredField(v, label: 'City'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _stateController,
                      label: 'State *',
                      hint: 'Karnataka',
                      validator: (v) =>
                          AppValidators.requiredField(v, label: 'State'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _pinController,
                label: 'PIN code (optional)',
                hint: '560052',
                keyboardType: TextInputType.number,
                validator: AppValidators.optionalPinCode,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Section 3: Guest and Budget Information
          _SectionCard(
            title: '3. Guests & Budget (INR ₹)',
            icon: Icons.currency_rupee_rounded,
            children: [
              AppTextField(
                controller: _guestsController,
                label: 'Expected number of guests *',
                hint: 'e.g. 250',
                prefixIcon: Icons.groups_outlined,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    AppValidators.positiveInt(v, label: 'Guest count'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _minBudgetController,
                      label: 'Minimum budget (₹) *',
                      hint: 'e.g. 150000',
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          AppValidators.positiveAmount(v, label: 'Min budget'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _maxBudgetController,
                      label: 'Maximum budget (₹) *',
                      hint: 'e.g. 300000',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final base = AppValidators.positiveAmount(
                          v,
                          label: 'Max budget',
                        );
                        if (base != null) return base;
                        final minVal = double.tryParse(
                          _minBudgetController.text.trim().replaceAll(',', ''),
                        );
                        final maxVal = double.tryParse(
                          v!.trim().replaceAll(',', ''),
                        );
                        if (minVal != null &&
                            maxVal != null &&
                            maxVal < minVal) {
                          return 'Must be >= min budget.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Section 4: Service Requirements
          _SectionCard(
            title: '4. Service Requirements',
            icon: Icons.checklist_rounded,
            children: [
              const Text(
                'Select one or more services required for this event *',
                style: TextStyle(
                  color: EventFlexTheme.textSecondary,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ServiceCategory.values.map((cat) {
                  final selected = _selectedServices.containsKey(cat);
                  return FilterChip(
                    label: Text(cat.label),
                    avatar: Icon(
                      cat.icon,
                      size: 16,
                      color: selected
                          ? EventFlexTheme.primaryPurple
                          : EventFlexTheme.textMuted,
                    ),
                    selected: selected,
                    selectedColor: EventFlexTheme.primaryPurpleLight,
                    checkmarkColor: EventFlexTheme.primaryPurple,
                    onSelected: (_) => _toggleService(cat),
                  );
                }).toList(),
              ),
              if (_serviceError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _serviceError!,
                  style: const TextStyle(
                    color: EventFlexTheme.errorRed,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (_selectedServices.isNotEmpty) ...[
                const SizedBox(height: 16),
                ..._selectedServices.values.map(
                  (draft) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: EventFlexTheme.scaffoldBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: EventFlexTheme.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                draft.category.icon,
                                size: 18,
                                color: EventFlexTheme.primaryPurple,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  draft.category.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _toggleService(draft.category),
                                icon: const Icon(Icons.close_rounded, size: 18),
                                tooltip: 'Remove service',
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AppTextField(
                            controller: draft.summaryController,
                            label: 'Service-specific requirements *',
                            hint: 'Menu style, decor theme, coverage hours...',
                            validator: (v) => AppValidators.requiredField(
                              v,
                              label: '${draft.category.label} requirements',
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: draft.quantityController,
                                  label: 'Qty / Team size',
                                  hint: 'e.g. 200 plates / 4 crew',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: draft.budgetController,
                                  label: 'Service budget (₹)',
                                  hint: 'Optional',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: draft.instructionsController,
                            label: 'Special instructions',
                            hint: 'Timing, dietary, setup access...',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Section 5: Final Details
          _SectionCard(
            title: '5. Additional Notes',
            icon: Icons.notes_rounded,
            children: [
              AppTextField(
                controller: _notesController,
                label: 'Additional notes (optional)',
                hint: 'Any overall instructions for prospective businesses',
                maxLines: 3,
              ),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Review Event Details',
            icon: Icons.visibility_outlined,
            onPressed: _proceedToReview,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    final minBudget =
        double.tryParse(_minBudgetController.text.trim().replaceAll(',', '')) ??
            0;
    final maxBudget =
        double.tryParse(_maxBudgetController.text.trim().replaceAll(',', '')) ??
            0;
    final guests = int.tryParse(_guestsController.text.trim()) ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        SurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _nameController.text.trim(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                '${_selectedCategory.label} • ${AppFormatters.dateRange(_combinedStart, _combinedEnd, isMultiDay: _isMultiDay)}',
                style: const TextStyle(
                  color: EventFlexTheme.primaryPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_startTime.format(context)} – ${_endTime.format(context)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Text(
                _descriptionController.text.trim(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Divider(height: 24),
              _ReviewRow(
                label: 'Venue',
                value:
                    '${_venueNameController.text.trim()}\n${_addressController.text.trim()}, ${_cityController.text.trim()}, ${_stateController.text.trim()}${_pinController.text.trim().isEmpty ? '' : ' - ${_pinController.text.trim()}'}',
              ),
              const SizedBox(height: 10),
              _ReviewRow(label: 'Expected guests', value: '$guests guests'),
              const SizedBox(height: 10),
              _ReviewRow(
                label: 'Budget range',
                value: AppFormatters.currencyRange(minBudget, maxBudget),
              ),
              if (_notesController.text.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                _ReviewRow(
                  label: 'Additional notes',
                  value: _notesController.text.trim(),
                ),
              ],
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
                'Service Requirements (${_selectedServices.length})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ..._selectedServices.values.map(
                (d) => Padding(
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
                        Text(
                          d.category.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: EventFlexTheme.primaryPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(d.summaryController.text.trim()),
                        if (d.quantityController.text.trim().isNotEmpty)
                          Text(
                            'Qty / Team: ${d.quantityController.text.trim()}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        if (d.budgetController.text.trim().isNotEmpty)
                          Text(
                            'Service Budget: ₹${d.budgetController.text.trim()}',
                            style: Theme.of(context).textTheme.bodySmall,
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
                label: 'Edit Details',
                icon: Icons.edit_outlined,
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() => _isReviewStep = false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: _isEditing ? 'Save Changes' : 'Submit Event',
                icon: Icons.check_circle_outline_rounded,
                isLoading: _isSubmitting,
                onPressed: _submitEvent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: EventFlexTheme.primaryPurple, size: 20),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 18, color: EventFlexTheme.textMuted),
        ),
        child: Text(
          value,
          style: const TextStyle(
            color: EventFlexTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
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
    );
  }
}

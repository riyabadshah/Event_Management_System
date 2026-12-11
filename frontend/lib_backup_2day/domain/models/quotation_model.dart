import 'package:frontend/domain/models/event_model.dart';

/// Status of a quotation lifecycle.
enum QuotationStatus {
  pending('Pending'),
  received('Received'),
  accepted('Accepted'),
  rejected('Rejected'),
  expired('Expired');

  const QuotationStatus(this.label);
  final String label;
}

/// Request sent by an Organizer to a Service Owner for a specific event requirement.
class QuotationRequest {
  const QuotationRequest({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.requirementId,
    required this.organizerId,
    required this.businessId,
    required this.businessName,
    required this.category,
    required this.requiredDateTime,
    required this.eventLocation,
    required this.expectedGuestCount,
    required this.requiredTeamSize,
    required this.minBudgetInr,
    required this.maxBudgetInr,
    required this.serviceDescription,
    required this.specialInstructions,
    required this.createdAt,
    required this.hasResponded,
  });

  final String id;
  final String eventId;
  final String eventName;
  final String requirementId;
  final String organizerId;
  final String businessId;
  final String businessName;
  final ServiceCategory category;
  final DateTime requiredDateTime;
  final String eventLocation;
  final int expectedGuestCount;
  final String requiredTeamSize;
  final double minBudgetInr;
  final double maxBudgetInr;
  final String serviceDescription;
  final String specialInstructions;
  final DateTime createdAt;
  final bool hasResponded;

  QuotationRequest copyWith({bool? hasResponded}) {
    return QuotationRequest(
      id: id,
      eventId: eventId,
      eventName: eventName,
      requirementId: requirementId,
      organizerId: organizerId,
      businessId: businessId,
      businessName: businessName,
      category: category,
      requiredDateTime: requiredDateTime,
      eventLocation: eventLocation,
      expectedGuestCount: expectedGuestCount,
      requiredTeamSize: requiredTeamSize,
      minBudgetInr: minBudgetInr,
      maxBudgetInr: maxBudgetInr,
      serviceDescription: serviceDescription,
      specialInstructions: specialInstructions,
      createdAt: createdAt,
      hasResponded: hasResponded ?? this.hasResponded,
    );
  }
}

/// Line item inside a quotation's price breakdown.
class QuotationPriceItem {
  const QuotationPriceItem({
    required this.label,
    required this.quantityInfo,
    required this.amountInr,
  });

  final String label;
  final String quantityInfo;
  final double amountInr;
}

/// Quotation provided by a Service Owner (or pending response).
class QuotationModel {
  const QuotationModel({
    required this.id,
    required this.requestId,
    required this.eventId,
    required this.eventName,
    required this.requirementId,
    required this.organizerId,
    required this.businessId,
    required this.businessName,
    required this.ownerName,
    required this.category,
    required this.quotedPriceInr,
    required this.proposedSchedule,
    required this.proposedTeamSize,
    required this.proposalDate,
    required this.validUntil,
    required this.status,
    required this.serviceDescription,
    required this.priceBreakdown,
    required this.includedServices,
    required this.excludedServices,
    required this.paymentTerms,
    required this.cancellationTerms,
    required this.additionalConditions,
    this.rejectionReason,
    this.isDemoData = true,
  });

  final String id;
  final String requestId;
  final String eventId;
  final String eventName;
  final String requirementId;
  final String organizerId;
  final String businessId;
  final String businessName;
  final String ownerName;
  final ServiceCategory category;
  final double? quotedPriceInr;
  final String proposedSchedule;
  final String proposedTeamSize;
  final DateTime proposalDate;
  final DateTime validUntil;
  final QuotationStatus status;
  final String serviceDescription;
  final List<QuotationPriceItem> priceBreakdown;
  final List<String> includedServices;
  final List<String> excludedServices;
  final String paymentTerms;
  final String cancellationTerms;
  final String additionalConditions;
  final String? rejectionReason;
  final bool isDemoData;

  bool get isExpired =>
      status == QuotationStatus.expired ||
      (status == QuotationStatus.received &&
          validUntil.isBefore(DateTime.now()));

  QuotationModel copyWith({
    QuotationStatus? status,
    String? rejectionReason,
  }) {
    return QuotationModel(
      id: id,
      requestId: requestId,
      eventId: eventId,
      eventName: eventName,
      requirementId: requirementId,
      organizerId: organizerId,
      businessId: businessId,
      businessName: businessName,
      ownerName: ownerName,
      category: category,
      quotedPriceInr: quotedPriceInr,
      proposedSchedule: proposedSchedule,
      proposedTeamSize: proposedTeamSize,
      proposalDate: proposalDate,
      validUntil: validUntil,
      status: status ?? this.status,
      serviceDescription: serviceDescription,
      priceBreakdown: priceBreakdown,
      includedServices: includedServices,
      excludedServices: excludedServices,
      paymentTerms: paymentTerms,
      cancellationTerms: cancellationTerms,
      additionalConditions: additionalConditions,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      isDemoData: isDemoData,
    );
  }
}

import 'package:frontend/domain/models/event_model.dart';

/// Sample/demo review displayed with clear demo labelling when no backend exists.
class BusinessReview {
  const BusinessReview({
    required this.id,
    required this.reviewerName,
    required this.eventType,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String id;
  final String reviewerName;
  final String eventType;
  final double rating;
  final String comment;
  final String dateLabel;
}

/// Represents a Service Owner business profile discoverable by organizers.
///
/// Staff members (waiters, decorators, helpers, photographers) are managed
/// internally by the Service Owner and do not have separate login accounts.
class ServiceBusiness {
  const ServiceBusiness({
    required this.id,
    required this.businessName,
    required this.ownerName,
    required this.primaryCategory,
    required this.categories,
    required this.location,
    required this.city,
    required this.yearsExperience,
    required this.shortDescription,
    required this.aboutBusiness,
    required this.servicesOffered,
    required this.portfolioHighlights,
    this.startingPriceInr,
    this.demoRating,
    this.demoReviewCount = 0,
    this.demoReviews = const [],
    this.contactSummary = 'Shared upon quotation request via EventFlex',
    this.isDemoData = true,
  });

  final String id;
  final String businessName;
  final String ownerName;
  final ServiceCategory primaryCategory;
  final List<ServiceCategory> categories;
  final String location;
  final String city;
  final int yearsExperience;
  final String shortDescription;
  final String aboutBusiness;
  final List<String> servicesOffered;
  final List<String> portfolioHighlights;
  final double? startingPriceInr;
  final double? demoRating;
  final int demoReviewCount;
  final List<BusinessReview> demoReviews;
  final String contactSummary;
  final bool isDemoData;
}

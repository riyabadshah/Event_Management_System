import 'package:flutter/material.dart';
import 'package:frontend/domain/models/booking_model.dart';
import 'package:frontend/domain/models/event_model.dart';
import 'package:frontend/domain/models/quotation_model.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';

/// Compact pill badge with high-contrast text and soft semantic tint.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  factory StatusBadge.event(EventStatus status) {
    return switch (status) {
      EventStatus.upcoming => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.primaryPurple,
          background: EventFlexTheme.primaryPurpleLight,
        ),
      EventStatus.completed => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.successGreen,
          background: EventFlexTheme.successBg,
        ),
      EventStatus.cancelled => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.errorRed,
          background: EventFlexTheme.errorBg,
        ),
    };
  }

  factory StatusBadge.requirement(RequirementStatus status) {
    return switch (status) {
      RequirementStatus.draft => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.textMuted,
          background: EventFlexTheme.scaffoldBackground,
        ),
      RequirementStatus.posted => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.accentBlue,
          background: EventFlexTheme.accentBlueLight,
        ),
      RequirementStatus.quotationsReceived => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.warningAmber,
          background: EventFlexTheme.warningBg,
        ),
      RequirementStatus.providerSelected => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.primaryPurple,
          background: EventFlexTheme.primaryPurpleLight,
        ),
      RequirementStatus.bookingConfirmed => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.successGreen,
          background: EventFlexTheme.successBg,
        ),
      RequirementStatus.cancelled => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.errorRed,
          background: EventFlexTheme.errorBg,
        ),
    };
  }

  factory StatusBadge.quotation(QuotationStatus status) {
    return switch (status) {
      QuotationStatus.pending => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.accentBlue,
          background: EventFlexTheme.accentBlueLight,
        ),
      QuotationStatus.received => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.primaryPurple,
          background: EventFlexTheme.primaryPurpleLight,
        ),
      QuotationStatus.accepted => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.successGreen,
          background: EventFlexTheme.successBg,
        ),
      QuotationStatus.rejected => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.errorRed,
          background: EventFlexTheme.errorBg,
        ),
      QuotationStatus.expired => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.textMuted,
          background: EventFlexTheme.scaffoldBackground,
        ),
    };
  }

  factory StatusBadge.booking(BookingStatus status) {
    return switch (status) {
      BookingStatus.pending => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.warningAmber,
          background: EventFlexTheme.warningBg,
        ),
      BookingStatus.confirmed => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.primaryPurple,
          background: EventFlexTheme.primaryPurpleLight,
        ),
      BookingStatus.inProgress => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.accentBlue,
          background: EventFlexTheme.accentBlueLight,
        ),
      BookingStatus.completed => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.successGreen,
          background: EventFlexTheme.successBg,
        ),
      BookingStatus.cancelled => StatusBadge(
          label: status.label,
          foreground: EventFlexTheme.errorRed,
          background: EventFlexTheme.errorBg,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

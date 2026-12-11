/// Formatting helpers for INR currency, dates, and relative timestamps.
class AppFormatters {
  AppFormatters._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats an amount in Indian Rupees (INR) using Indian grouping (e.g. ₹1,25,000).
  static String currency(double amount) {
    final rounded = amount.round();
    final isNegative = rounded < 0;
    final digits = rounded.abs().toString();

    if (digits.length <= 3) {
      return '${isNegative ? '-' : ''}₹$digits';
    }

    final lastThree = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < remaining.length; i++) {
      final reverseIdx = remaining.length - i;
      if (i > 0 && reverseIdx % 2 == 0) {
        buffer.write(',');
      }
      buffer.write(remaining[i]);
    }
    return '${isNegative ? '-' : ''}₹$buffer,$lastThree';
  }

  static String currencyRange(double minInr, double maxInr) {
    return '${currency(minInr)} – ${currency(maxInr)}';
  }

  static String shortDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String dateRange(DateTime start, DateTime end, {bool isMultiDay = false}) {
    if (!isMultiDay ||
        (start.year == end.year &&
            start.month == end.month &&
            start.day == end.day)) {
      return shortDate(start);
    }
    return '${_months[start.month - 1]} ${start.day} – ${_months[end.month - 1]} ${end.day}, ${end.year}';
  }

  static String timeOfDay(DateTime date) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  static String dateTime(DateTime date) {
    return '${shortDate(date)} • ${timeOfDay(date)}';
  }

  static String relativeTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return shortDate(timestamp);
  }

  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

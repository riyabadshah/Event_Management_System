/// Form field validators for EventFlex authentication and event forms.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneRegex = RegExp(
    r'^\+?[0-9\s\-\(\)]{7,18}$',
  );

  static bool isValidEmail(String value) => _emailRegex.hasMatch(value.trim());

  static bool isValidPhone(String value) {
    final trimmed = value.trim();
    if (!_phoneRegex.hasMatch(trimmed)) return false;
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    return digitsOnly.length >= 10 && digitsOnly.length <= 15;
  }

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required.';
    }
    if (value.trim().length < 2) {
      return 'Enter at least 2 characters.';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required.';
    }
    if (!isValidEmail(value)) {
      return 'Enter a valid email address (e.g. name@domain.com).';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required.';
    }
    if (!isValidPhone(value)) {
      return 'Enter a valid phone number (10–15 digits).';
    }
    return null;
  }

  static String? emailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address or phone number is required.';
    }
    final trimmed = value.trim();
    if (trimmed.contains('@')) {
      return isValidEmail(trimmed)
          ? null
          : 'Enter a valid email address.';
    }
    return isValidPhone(trimmed)
        ? null
        : 'Enter a valid email address or 10–15 digit phone number.';
  }

  static String? password(String? value, {bool enforceStrength = true}) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (enforceStrength && !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least one number for security.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? positiveInt(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid positive number.';
    }
    return null;
  }

  static String? positiveAmount(String? value, {String label = 'Amount'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    final cleaned = value.trim().replaceAll(',', '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed <= 0) {
      return 'Enter an amount greater than 0.';
    }
    return null;
  }

  static String? optionalPinCode(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Enter a valid 6-digit PIN code.';
    }
    return null;
  }
}

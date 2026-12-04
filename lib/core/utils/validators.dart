import '../constants/app_constants.dart';

/// Pure validation helpers shared by BLoCs and UI forms.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneDigitsRegex = RegExp(r'\d');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Full name is required.';
    }
    if (trimmed.length < 2) {
      return 'Enter at least 2 characters for your name.';
    }
    if (trimmed.length > 80) {
      return 'Name must be 80 characters or fewer.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Phone number is required.';
    }
    if (!RegExp(r'^[+\d\s().-]+$').hasMatch(trimmed)) {
      return 'Phone number contains invalid characters.';
    }
    final digitCount = _phoneDigitsRegex.allMatches(trimmed).length;
    if (digitCount < 7 || digitCount > 15) {
      return 'Enter a valid phone number (7–15 digits).';
    }
    return null;
  }

  static String? validateOptionalText(
    String? value, {
    String fieldLabel = 'Field',
    int maxLength = 80,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxLength) {
      return '$fieldLabel must be $maxLength characters or fewer.';
    }
    return null;
  }

  static String? validateBugTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a short bug or feedback title.';
    }
    if (trimmed.length < AppConstants.minTitleLength) {
      return 'Title must be at least ${AppConstants.minTitleLength} characters.';
    }
    if (trimmed.length > AppConstants.maxTitleLength) {
      return 'Title must be ${AppConstants.maxTitleLength} characters or fewer.';
    }
    return null;
  }

  static String? validateBugDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please describe what happened.';
    }
    if (trimmed.length < AppConstants.minDescriptionLength) {
      return 'Provide at least ${AppConstants.minDescriptionLength} characters so we can investigate.';
    }
    if (trimmed.length > AppConstants.maxDescriptionLength) {
      return 'Description must be ${AppConstants.maxDescriptionLength} characters or fewer.';
    }
    return null;
  }
}

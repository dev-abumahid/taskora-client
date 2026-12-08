import "package:service_marketplace_au_frontend/app/constants/app_constants.dart";

class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final regex = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value, [String field = 'Password']) {
    if (value == null || value.isEmpty) return '$field is required';
    if (value.length < 8) return '$field must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(value)) {
      return '$field must contain at least one letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return '$field must contain at least one number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return '$field must contain at least one special character';
    }
    return null;
  }

  static String? name(String? value, [String field = 'Name']) {
    if (value == null || value.trim().isEmpty) return '$field is required';

    final trimmed = value.trim();
    if (trimmed.length < 2) return '$field must be at least 2 characters';

    // Allows letters, hyphens, apostrophes, and at most ONE space total
    if (!RegExp(r"^[a-zA-Z'\-]+( [a-zA-Z'\-]+)?$").hasMatch(trimmed)) {
      return '$field can only contain letters, hyphens, apostrophes, and maximum one space';
    }

    return null;
  }

  static String? singleName(String? value, [String field = 'First name']) {
    if (value == null || value.trim().isEmpty) return '$field is required';

    final trimmed = value.trim();
    if (trimmed.length < 2) return '$field must be at least 2 characters';

    // Allows only letters, hyphens, and apostrophes (NO spaces allowed)
    if (!RegExp(r"^[a-zA-Z'\-]+$").hasMatch(trimmed)) {
      return '$field can only contain letters, hyphens, and apostrophes';
    }

    return null;
  }

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.isEmpty) return '$field is required';
    return null;
  }

  /// Validates a full E.164-style phone (e.g. +61400000000).
  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Phone is required';
    final regex = RegExp(r'^\+[0-9]{7,15}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid phone number';
    return null;
  }

  static String? phoneDigits(String? value) {
    final cleanValue = value?.trim();

    // 1. Check for empty/null value
    if (cleanValue == null || cleanValue.isEmpty) {
      return 'Phone number is required';
    }

    // 2. Check if it contains non-digit characters
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return 'Phone number must contain only digits';
    }

    // 3. Check if it starts with 4
    if (!cleanValue.startsWith('4')) {
      return 'Phone number must start with 4';
    }

    // 4. Check for exact length of 9 digits
    if (cleanValue.length != 9) {
      return 'Phone number must be exactly 9 digits';
    }

    return null;
  }

  static String? positiveNumber(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    final parsed = int.tryParse(value.trim());
    if (parsed == null) return '$field must be a whole number';
    if (parsed <= 0) return '$field must be greater than 0';
    return null;
  }

  /// Business identifiers (ABN, ACN)
  static String? abn(String? value) {
    if (value == null || value.trim().isEmpty) return 'ABN is required';
    final abnRegex = RegExp(r'^\d{2}\s?\d{3}\s?\d{3}\s?\d{3}$');
    if (!abnRegex.hasMatch(value.trim()))
      return 'Invalid ABN format (e.g. 12 345 678 901)';
    return null;
  }

  static String? acn(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final acnRegex = RegExp(r'^\d{3}\s?\d{3}\s?\d{3}$');
    if (!acnRegex.hasMatch(value.trim()))
      return 'Invalid ACN format (e.g. 123 456 789)';
    return null;
  }

  static String? field(
    String? value, {
    String name = 'This field',
    int minLength = 5,
    int maxLength = 100,
  }) {
    final trimmed = value?.trim() ?? '';

    if (trimmed.isEmpty) {
      return '$name is required.';
    }

    if (trimmed.length < minLength) {
      return '$name must be at least $minLength characters long.';
    }

    if (trimmed.length > maxLength) {
      return '$name cannot exceed $maxLength characters.';
    }

    return null;
  }

  static String? notNull(String? value, {String name = 'This field'}) {
    final trimmed = value?.trim() ?? '';

    if (trimmed.isEmpty) return '$name is required';

    return null;
  }

  static String getImageContentType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }

  static String? budget(
    String? value, {
    String name = 'Budget',
    double min = AppConstants.minDefaultPrice,
    double max = AppConstants.maxDefaultPrice,
  }) {
    final trimmed = value?.trim() ?? '';

    if (trimmed.isEmpty) {
      return '$name is required.';
    }

    final parsedBudget = double.tryParse(trimmed);
    if (parsedBudget == null) {
      return 'Please enter a valid $name amount.';
    }

    // if (parsedBudget < min) {
    //   return '$name must be at least \$${min.toStringAsFixed(0)}.';
    // }

    // if (parsedBudget > max) {
    //   return '$name cannot exceed \$${max.toStringAsFixed(0)}.';
    // }

    return null;
  }
}

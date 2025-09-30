/// Form field validation utility class
class FormValidators {
  /// Validate required field
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  /// Validate number field
  static String? number(String? value, {String? fieldName, double? min, double? max}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }

    final number = double.tryParse(value);
    if (number == null) {
      return '${fieldName ?? 'This field'} must be a valid number';
    }

    if (min != null && number < min) {
      return '${fieldName ?? 'Value'} must be at least $min';
    }

    if (max != null && number > max) {
      return '${fieldName ?? 'Value'} must not exceed $max';
    }

    return null;
  }

  /// Validate integer field
  static String? integer(String? value, {String? fieldName, int? min, int? max}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return '${fieldName ?? 'This field'} must be a valid whole number';
    }

    if (min != null && number < min) {
      return '${fieldName ?? 'Value'} must be at least $min';
    }

    if (max != null && number > max) {
      return '${fieldName ?? 'Value'} must not exceed $max';
    }

    return null;
  }

  /// Validate IFSC code
  static String? ifscCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'IFSC code is required';
    }

    // IFSC code format: 4 letters, 7 characters (letters or digits)
    final ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
    if (!ifscRegex.hasMatch(value.toUpperCase())) {
      return 'Invalid IFSC code format (e.g., HDFC0000001)';
    }

    return null;
  }

  /// Validate bank name
  static String? bankName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bank name is required';
    }

    if (value.trim().length < 2) {
      return 'Bank name must be at least 2 characters';
    }

    if (value.trim().length > 100) {
      return 'Bank name must not exceed 100 characters';
    }

    return null;
  }

  /// Validate branch name
  static String? branchName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Branch name is required';
    }

    if (value.trim().length < 2) {
      return 'Branch name must be at least 2 characters';
    }

    if (value.trim().length > 100) {
      return 'Branch name must not exceed 100 characters';
    }

    return null;
  }

  /// Validate FD/Certificate number
  static String? fdNumber(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'Number'} is required';
    }

    if (value.trim().length < 3) {
      return '${fieldName ?? 'Number'} must be at least 3 characters';
    }

    if (value.trim().length > 50) {
      return '${fieldName ?? 'Number'} must not exceed 50 characters';
    }

    return null;
  }

  /// Validate investment name
  static String? investmentName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Investment name is required';
    }

    if (value.trim().length < 3) {
      return 'Investment name must be at least 3 characters';
    }

    if (value.trim().length > 200) {
      return 'Investment name must not exceed 200 characters';
    }

    return null;
  }

  /// Validate nominee name
  static String? nomineeName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nominee name is required';
    }

    if (value.trim().length < 2) {
      return 'Nominee name must be at least 2 characters';
    }

    // Check if name contains only letters, spaces, and basic punctuation
    final nameRegex = RegExp(r"^[a-zA-Z\s.'-]+$");
    if (!nameRegex.hasMatch(value.trim())) {
      return 'Nominee name can only contain letters, spaces, and basic punctuation';
    }

    return null;
  }

  /// Validate relationship
  static String? relationship(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Relationship is required';
    }

    if (value.trim().length < 2) {
      return 'Relationship must be at least 2 characters';
    }

    return null;
  }

  /// Validate principal amount
  static String? principalAmount(String? value) {
    final error = number(value, fieldName: 'Principal amount', min: 1000, max: 100000000);
    if (error != null) return error;

    return null;
  }

  /// Validate interest rate
  static String? interestRate(String? value) {
    final error = number(value, fieldName: 'Interest rate', min: 0.1, max: 20);
    if (error != null) return error;

    return null;
  }

  /// Validate tenure in months
  static String? tenureMonths(String? value) {
    final error = integer(value, fieldName: 'Tenure', min: 1, max: 360);
    if (error != null) return error;

    return null;
  }

  /// Validate maturity amount
  static String? maturityAmount(String? value, {double? principalAmount}) {
    final error = number(value, fieldName: 'Maturity amount', min: 0);
    if (error != null) return error;

    if (principalAmount != null) {
      final maturity = double.tryParse(value!);
      if (maturity != null && maturity < principalAmount) {
        return 'Maturity amount must be greater than principal amount';
      }
    }

    return null;
  }

  /// Combine multiple validators
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}

/// Form validators. Each returns an error message, or null when valid.
class AppValidators {
  const AppValidators._();

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    final missing = required(value, field: 'Email');
    if (missing != null) return missing;
    if (!_email.hasMatch(value!.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final missing = required(value, field: 'Password');
    if (missing != null) return missing;
    if (value!.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final missing = required(value, field: 'Confirm password');
    if (missing != null) return missing;
    if (value != original) return 'Passwords do not match';
    return null;
  }
}

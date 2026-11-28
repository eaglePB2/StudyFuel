/// Client-side form rules. They mirror docs/api/auth-v1.md; the server stays
/// the authority. Each returns an error message, or null when valid.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^(?:\+?60|0)1\d{8,9}$');

  static String? name(String v) {
    final t = v.trim();
    if (t.isEmpty) return 'Enter your name.';
    if (t.length > 100) return 'Name can be at most 100 characters.';
    return null;
  }

  static String? email(String v) {
    final t = v.trim();
    if (t.isEmpty) return 'Enter your email.';
    if (!_email.hasMatch(t)) return 'Enter a valid email, like you@school.edu.';
    return null;
  }

  /// Malaysian mobile: 01XXXXXXXX(X), 601... or +601..., spaces and dashes
  /// ignored.
  static String? phone(String v) {
    if (v.trim().isEmpty) return 'Enter your phone number.';
    if (!_phone.hasMatch(stripPhone(v))) {
      return 'Enter a Malaysian mobile number, like 012-345 6789.';
    }
    return null;
  }

  /// Phone without spaces and dashes.
  static String stripPhone(String v) => v.replaceAll(RegExp(r'[\s-]'), '');

  /// E.164 form (`+601...`) of a valid phone.
  static String normalizePhone(String v) {
    final s = stripPhone(v);
    if (s.startsWith('+')) return s;
    if (s.startsWith('60')) return '+$s';
    return '+6$s';
  }

  /// Rules for choosing a password (register, reset).
  static String? newPassword(String v) {
    if (v.isEmpty) return 'Enter a password.';
    if (v.length < 8) return 'Use at least 8 characters.';
    if (!RegExp('[A-Za-z]').hasMatch(v) || !RegExp('[0-9]').hasMatch(v)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  /// Login only asks that something was typed.
  static String? passwordRequired(String v) =>
      v.isEmpty ? 'Enter your password.' : null;

  static String? Function(String) confirm(String Function() password) => (v) {
    if (v.isEmpty) return 'Confirm your password.';
    if (v != password()) return 'Passwords do not match.';
    return null;
  };

  static String? code(String v) {
    if (v.isEmpty) return 'Enter the 6-digit code.';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'The code has 6 digits.';
    return null;
  }
}

/// Client-side form rules mirroring docs/api/partner-store-v1.md; the server
/// stays the authority. Each returns an error message, or null when valid.
/// Optional fields accept an empty value (sent as null).
abstract final class StoreValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phoneChars = RegExp(r'^\+?[0-9 -]*$');

  static String? name(String v) {
    final n = v.trim().length;
    return n < 2 || n > 80 ? 'Enter a name, 2 to 80 characters.' : null;
  }

  static String? description(String v) => v.trim().length > 500
      ? 'Description can be at most 500 characters.'
      : null;

  static String? address(String v) =>
      v.trim().length > 200 ? 'Address can be at most 200 characters.' : null;

  /// Digits, spaces, `-` and a leading `+`, 7 to 20 characters (landlines ok).
  static String? phone(String v) {
    final t = v.trim();
    if (t.isEmpty) return null;
    return _phoneChars.hasMatch(t) && t.length >= 7 && t.length <= 20
        ? null
        : 'Enter a phone number of 7 to 20 digits, like 03-1234 5678.';
  }

  /// A whole number from 1 to 50.
  static String? slotCapacity(String v) {
    final n = int.tryParse(v.trim());
    return n == null || n < 1 || n > 50 ? 'Enter a number from 1 to 50.' : null;
  }

  static String? email(String v) {
    final t = v.trim();
    if (t.isEmpty) return null;
    return _email.hasMatch(t) && t.length <= 120
        ? null
        : 'Enter a valid email, like stall@example.com.';
  }
}

const pickupPrefix = 'studyfuel:pickup:';

/// The token of a `studyfuel:pickup:{token}` QR payload, or null for any
/// other payload.
String? parsePickupPayload(String raw) {
  final s = raw.trim();
  if (!s.startsWith(pickupPrefix)) return null;
  final token = s.substring(pickupPrefix.length).trim();
  return token.isEmpty ? null : token;
}

final _sixChars = RegExp(r'^[A-Z0-9]{6}$');

/// The six characters of a typed order code (trimmed, upper-cased, a leading
/// `SF-` dropped), or null if it is not exactly six letters or digits.
String? normalizeTypedCode(String raw) {
  var s = raw.trim().toUpperCase();
  if (s.startsWith('SF-')) s = s.substring(3);
  return _sixChars.hasMatch(s) ? s : null;
}

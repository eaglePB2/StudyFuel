/// Strict JSON readers for browse models. A wrong type or a missing required
/// key throws [FormatException]; the repository maps that to an unknown error.
extension JsonRead on Map<String, dynamic> {
  T req<T>(String key) {
    final v = this[key];
    if (v is! T) throw FormatException('"$key" is missing or not a $T');
    return v;
  }

  T? opt<T>(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is! T) throw FormatException('"$key" is not a $T');
    return v;
  }

  /// An ISO-8601 timestamp (with offset) or null.
  DateTime? optTime(String key) {
    final v = opt<String>(key);
    return v == null ? null : DateTime.parse(v);
  }

  Map<String, dynamic> obj(String key) => asMap(this[key], key);

  List<T> list<T>(String key, T Function(Object? e) f) {
    final v = this[key];
    if (v is! List) throw FormatException('"$key" is not a list');
    return v.map(f).toList(growable: false);
  }
}

Map<String, dynamic> asMap(Object? v, [String what = 'object']) {
  if (v is! Map) throw FormatException('$what is not an object');
  return v.cast<String, dynamic>();
}

/// A non-blank string or null.
String? blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s;

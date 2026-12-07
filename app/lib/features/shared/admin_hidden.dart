/// An admin's hide of a food, stall or review. Absent or null JSON means not
/// hidden; a malformed value never throws.
class AdminHidden {
  const AdminHidden({this.reason = ''});

  /// Null when [json] is not an object (not hidden).
  static AdminHidden? tryParse(Object? json) {
    if (json is! Map) return null;
    final reason = json['reason'];
    return AdminHidden(reason: reason is String ? reason.trim() : '');
  }

  final String reason;
}

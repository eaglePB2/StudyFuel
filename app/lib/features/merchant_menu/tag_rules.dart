/// Tag rules of docs/api/partner-menu-v1.md "Tag normalisation". The server
/// stays the authority; this keeps obviously bad tags off the chip row.
const maxTags = 5;

final _tagShape = RegExp(r'^[a-z0-9]+( [a-z0-9]+)*$');

/// Trim, collapse inner whitespace, lowercase.
String normaliseTag(String raw) =>
    raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Whether an already normalised tag is acceptable (2 to 24 letters, digits
/// and single spaces).
bool isValidTag(String tag) =>
    tag.length >= 2 && tag.length <= 24 && _tagShape.hasMatch(tag);

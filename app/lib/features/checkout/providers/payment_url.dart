/// True when the web-view navigation [url] is the server-given [target]: same
/// scheme, host, port and path, and every query parameter of [target] present
/// with the same value. The provider's extra parameters (PayPal's `token`, `PayerID`) are
/// fine. An empty or unparseable [target] or [url] never matches.
bool urlMatches(String url, String target) {
  final t = Uri.tryParse(target);
  final u = Uri.tryParse(url);
  if (t == null || u == null || !t.hasScheme || t.host.isEmpty) return false;
  if (t.scheme != u.scheme || t.host != u.host) return false;
  if (t.port != u.port || t.path != u.path) return false;
  try {
    final have = u.queryParameters;
    return t.queryParameters.entries.every((e) => have[e.key] == e.value);
  } on FormatException {
    return false;
  }
}

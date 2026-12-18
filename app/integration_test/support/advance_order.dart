import 'dart:convert';
import 'dart:io';

import 'package:studyfuel/core/config/app_config.dart';

/// Backend origin for web routes outside `/api`:
/// `http://10.0.2.2:8000/api` -> `http://10.0.2.2:8000`.
String backendOrigin(String apiBaseUrl) {
  final u = Uri.parse(apiBaseUrl);
  return Uri(
    scheme: u.scheme,
    host: u.host,
    port: u.hasPort ? u.port : null,
  ).toString();
}

/// Moves order [code] forward to [status] (`preparing`, `ready`, `collected`),
/// like the stall would, via the backend's dev-only, unauthenticated
/// `POST /dev/orders/{code}/advance` (docs/api/orders-v1.md). Throws on any
/// response other than 200 (404 not_found, 422 invalid_transition).
Future<void> advanceOrder(String code, String status) async {
  final client = HttpClient();
  try {
    final url = '${backendOrigin(kApiBaseUrl)}/dev/orders/$code/advance';
    final req = await client.postUrl(Uri.parse(url));
    req.headers.contentType = ContentType.json;
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    req.write(jsonEncode({'status': status}));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      throw StateError('advanceOrder $code -> $status: ${res.statusCode} $body');
    }
  } finally {
    client.close(force: true);
  }
}

/// Deletes order [code] with its lines, payments and ratings, via the backend's
/// dev-only `DELETE /dev/orders/{code}` (docs/api/orders-v1.md), so a test that
/// runs against the dev database leaves no order or review behind. Never throws:
/// it runs in a tear-down and must not hide the test's own failure.
Future<void> forgetOrder(String code) async {
  final client = HttpClient();
  try {
    final url = '${backendOrigin(kApiBaseUrl)}/dev/orders/$code';
    final req = await client.deleteUrl(Uri.parse(url));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final res = await req.close();
    await res.drain<void>();
  } on Object {
    // best effort
  } finally {
    client.close(force: true);
  }
}

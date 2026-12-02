import 'dart:convert';
import 'dart:io';

import 'package:studyfuel/core/config/app_config.dart';

import 'advance_order.dart' show backendOrigin;

/// A paid demo order made by [createDemoOrder].
class DemoOrder {
  const DemoOrder({
    required this.id,
    required this.code,
    required this.pickupToken,
  });

  final int id;

  /// Printed code, `SF-XXXXXX`.
  final String code;

  /// What the student's QR holds after `studyfuel:pickup:`.
  final String pickupToken;

  /// The six characters after `SF-`, as the cook types them.
  String get typedCode => code.substring(3);
}

/// Puts a new `paid` order at the stall of [merchantEmail] through the
/// backend's dev-only, unauthenticated `POST /dev/partner/demo-order`
/// (docs/api/partner-orders-v1.md). Throws on any response other than 201.
Future<DemoOrder> createDemoOrder({
  String merchantEmail = 'merchant@studyfuel.test',
}) async {
  final client = HttpClient();
  try {
    final url = '${backendOrigin(kApiBaseUrl)}/dev/partner/demo-order';
    final req = await client.postUrl(Uri.parse(url));
    req.headers.contentType = ContentType.json;
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    req.write(jsonEncode({'merchant_email': merchantEmail}));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 201) {
      throw StateError('createDemoOrder $merchantEmail: ${res.statusCode} $body');
    }
    final data =
        (jsonDecode(body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    return DemoOrder(
      id: data['id'] as int,
      code: data['code'] as String,
      pickupToken: data['pickup_token'] as String,
    );
  } finally {
    client.close(force: true);
  }
}

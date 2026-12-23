import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/checkout/payment_web_view.dart';

/// Stands in for the platform web view, which a test cannot tap into. It does
/// what a student's tap on the backend's demo card page does: opens the
/// page, follows its "Pay" link without following the redirect, and
/// navigates to the `Location` it answers with (the return_url).
class DemoCardPaymentPage extends StatelessWidget {
  const DemoCardPaymentPage({required this.spec, super.key});

  final PaymentWebViewSpec spec;

  Future<String> _approveTarget() async {
    final client = HttpClient();
    try {
      final page = Uri.parse(spec.approveUrl);
      final html = await _get(client, page);
      final link = RegExp(
        r'<a[^>]*href="([^"]+)"[^>]*>\s*Pay\b',
        caseSensitive: false,
      ).firstMatch(html.body)!.group(1)!.replaceAll('&amp;', '&');
      final approve = await _get(client, page.resolve(link));
      return approve.location ?? page.resolve(link).toString();
    } finally {
      client.close(force: true);
    }
  }

  Future<({String body, String? location})> _get(
    HttpClient client,
    Uri url,
  ) async {
    final request = await client.getUrl(url)
      ..followRedirects = false;
    final response = await request.close();
    final body = await response.fold<List<int>>(
      [],
      (all, chunk) => all..addAll(chunk),
    );
    return (
      body: String.fromCharCodes(body),
      location: response.headers.value(HttpHeaders.locationHeader),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Card payment (demo)'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async => spec.allowNavigation(await _approveTarget()),
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }
}

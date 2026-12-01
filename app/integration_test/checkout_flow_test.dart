import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/checkout/payment_web_view.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

import 'support/helpers.dart';

/// Stands in for the platform web view, which a test cannot tap into. It does
/// what a student's tap on the backend's fake PayPal page does: opens the
/// page, follows its "Approve" link without following the redirect, and
/// navigates to the `Location` it answers with (the return_url).
class _FakePayPalPage extends StatelessWidget {
  const _FakePayPalPage({required this.spec});

  final PaymentWebViewSpec spec;

  Future<String> _approveTarget() async {
    final client = HttpClient();
    try {
      final page = Uri.parse(spec.approveUrl);
      final html = await _get(client, page);
      final link = RegExp(
        r'<a[^>]*href="([^"]+)"[^>]*>\s*Approve',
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
      child: FilledButton(
        onPressed: () async => spec.allowNavigation(await _approveTarget()),
        child: const Text('Approve on fake PayPal'),
      ),
    );
  }
}

Finder _foodCard(String name) =>
    find.byWidgetPredicate((w) => w is SfFoodCard && w.name == name);

Finder _merchantCard(String name) =>
    find.byWidgetPredicate((w) => w is SfMerchantCard && w.name == name);

Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    pumpUntilFound(tester, finder, timeout: const Duration(seconds: 30));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P4 cart and checkout against the real backend', (
    tester,
  ) async {
    await const SecureTokenStore().clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          paymentWebViewBuilderProvider.overrideWithValue(
            (spec) => _FakePayPalPage(spec: spec),
          ),
        ],
        child: const StudyfuelApp(),
      ),
    );
    await _waitFor(tester, find.text('Welcome back'));
    await registerFreshStudent(tester);
    await _waitFor(tester, find.byType(StudentShell));

    // 1. Add Cheese Fries from Midnight Bites (demo), the all-day stall, so the 30-min closing rule never trips.
    await _waitFor(tester, _merchantCard('Midnight Bites (demo)'));
    await tapOn(tester, _merchantCard('Midnight Bites (demo)'));
    // Home also lists this food; wait for the stall page so the tap hits its card.
    await _waitFor(tester, find.text('Opening hours'));
    await _waitFor(tester, _foodCard('Cheese Fries'));
    await tapOn(tester, _foodCard('Cheese Fries'));
    await _waitFor(tester, find.text('Add to cart · RM 6.00'));
    await tapOn(tester, find.text('Add to cart · RM 6.00'));
    await _waitFor(tester, find.text('Added to cart'));
    await tapOn(tester, find.text('View cart'));

    // 2. Cart tab, then checkout.
    await _waitFor(tester, find.text('Subtotal'));
    expect(find.text('Cheese Fries'), findsWidgets); // food details may still be under the shell
    await tapOn(tester, find.text('Checkout'));
    await _waitFor(tester, find.text('Invoice summary'));
    expect(find.text('Self-pickup'), findsOneWidget);
    expect(find.text('Ready about 30 min after payment'), findsOneWidget);

    // 3. Pay with PayPal (fake driver), approve on its page.
    await tapOn(tester, find.text('Pay with PayPal · RM 6.00'));
    await _waitFor(tester, find.text('Approve on fake PayPal'));
    await tapOn(tester, find.text('Approve on fake PayPal'));

    // 4. Success: the order code is on screen and the cart is empty.
    await _waitFor(tester, find.text('Payment successful'));
    final code = find.byWidgetPredicate(
      (w) =>
          w is SelectableText &&
          RegExp(r'^SF-[A-Z0-9]{6}$').hasMatch(w.data ?? ''),
    );
    expect(code, findsOneWidget);
    expect(prefs.getKeys().where((k) => k.startsWith('cart.v1.')), isEmpty);

    await tapOn(tester, find.text('Back to menu'));
    await _waitFor(tester, find.byType(StudentShell));
  });
}

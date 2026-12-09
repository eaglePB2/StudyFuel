// Needs the backend's refunded-order dev hook (APP_ENV=local); see _seedRefundedOrder.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/config/app_config.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

import 'support/advance_order.dart' show backendOrigin;
import 'support/helpers.dart';

// TODO(AF-P3): wire to backend refunded-order seed once merged. The route and
// body below are a guess: replace them with the real dev hook.
const _refundReason = 'Stall closed early';

/// Gives the student [email] one refunded order (reason [_refundReason]) and
/// returns its code. Dev-only, unauthenticated, like `advanceOrder`.
Future<String> _seedRefundedOrder(String email) async {
  final client = HttpClient();
  try {
    final url = '${backendOrigin(kApiBaseUrl)}/dev/student/refunded-order';
    final req = await client.postUrl(Uri.parse(url));
    req.headers.contentType = ContentType.json;
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    req.write(jsonEncode({'email': email, 'reason': _refundReason}));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 201) {
      throw StateError('_seedRefundedOrder $email: ${res.statusCode} $body');
    }
    final data = (jsonDecode(body) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return data['code'] as String;
  } finally {
    client.close(force: true);
  }
}

Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    pumpUntilFound(tester, finder, timeout: const Duration(seconds: 30));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AF-P3 student sees a refunded order in History', (tester) async {
    await const SecureTokenStore().clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const StudyfuelApp(),
      ),
    );
    await _waitFor(tester, find.text('Welcome back'));
    final email = await registerFreshStudent(tester);
    await _waitFor(tester, find.byType(StudentShell));
    final code = await _seedRefundedOrder(email);

    // History lists it with the badge.
    await tapOn(tester, find.text('Orders'));
    await tapOn(tester, find.text('History'));
    await _waitFor(tester, find.text('#$code'));
    expect(find.text('Refunded'), findsWidgets);

    // Details: refund notice, no QR, no rating.
    await tapOn(tester, find.text('#$code'));
    await _waitFor(tester, find.textContaining('Refunded on'));
    expect(find.textContaining(_refundReason), findsOneWidget);
    expect(find.byType(SfQrPanel), findsNothing);
    expect(find.text('Save rating'), findsNothing);
    expect(find.byType(SfRatingInput), findsNothing);
  });
}

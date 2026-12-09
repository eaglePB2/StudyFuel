// Needs the demo order from `studyfuel:demo-refunded-order` (see _code below).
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

import 'support/helpers.dart';

// The demo order comes from the backend dev command (idempotent, local only),
// run on the host before this test:
//   docker compose -p studyfuel exec -T app php artisan studyfuel:demo-refunded-order
// It gives student@studyfuel.test the refunded order SF-DEMRFD.
const _code = 'SF-DEMRFD';
const _refundReason = 'Demo: the stall ran out of rice';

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
    await typeInto(tester, sfField('Email'), 'student@studyfuel.test');
    await typeInto(tester, sfField('Password'), 'student-password');
    await tapOn(tester, find.text('Log in'));
    await _waitFor(tester, find.byType(StudentShell));

    // History lists it with the badge.
    await tapOn(tester, find.text('Orders'));
    await tapOn(tester, find.text('History'));
    await _waitFor(tester, find.text('#$_code'));
    expect(find.text('Refunded'), findsWidgets);

    // Details: refund notice, no QR, no rating.
    await tapOn(tester, find.text('#$_code'));
    await _waitFor(tester, find.textContaining('Refunded on'));
    expect(find.textContaining(_refundReason), findsOneWidget);
    expect(find.byType(SfQrPanel), findsNothing);
    expect(find.text('Save rating'), findsNothing);
    expect(find.byType(SfRatingInput), findsNothing);
  });
}

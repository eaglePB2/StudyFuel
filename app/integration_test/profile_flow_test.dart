// Needs the SF-P6 profile endpoints (PATCH /me, PUT /me/password, GET
// /me/stats) on the backend. The photo flow is not covered here.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/profile/change_password_screen.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

import 'support/helpers.dart';

const _newPassword = 'N3wPassw0rd!y';

// Backend dependency (AF-P2): the FAQ seed must publish this category with
// this question. Rename here if the seeder uses other copy.
const _seededFaqCategory = 'Ordering & pickup';
const _seededFaqQuestion = 'How do I order and pick up?';

Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    pumpUntilFound(tester, finder, timeout: const Duration(seconds: 30));

Future<void> _openProfileTab(WidgetTester tester) async {
  await tapOn(tester, find.text('Profile'));
  await _waitFor(tester, find.text('Edit profile'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P6 edit profile, change password, theme and FAQ', (tester) async {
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

    // Profile tab: who I am, and the stats line.
    await _openProfileTab(tester);
    await _waitFor(tester, find.text('Integration Tester'));
    await _waitFor(tester, find.textContaining('0 orders collected'));

    // Edit name and phone.
    await tapOn(tester, find.text('Edit profile'));
    await _waitFor(tester, find.text('Save'));
    await typeInto(tester, sfField('Name'), 'Renamed Tester');
    await typeInto(tester, sfField('Phone'), '013-555 0101');
    await tapOn(tester, find.text('Save'));
    // The field itself holds the new name, so wait for the screen to close.
    await pumpUntilGone(
      tester,
      find.text('Save'),
      timeout: const Duration(seconds: 15),
    );
    await _waitFor(tester, find.text('Renamed Tester'));

    // Change password: stays signed in and says so.
    await tapOn(tester, find.text('Change password'));
    await _waitFor(tester, find.text('Current password'));
    await typeInto(tester, sfField('Current password'), 'Passw0rd!x');
    await typeInto(tester, sfField('New password'), _newPassword);
    await typeInto(tester, sfField('Confirm new password'), _newPassword);
    await tapOn(tester, find.text('Change password').last);
    await _waitFor(tester, find.text(ChangePasswordScreen.doneMessage));
    expect(find.byType(StudentShell), findsOneWidget);

    // Log out, then log in with the new password.
    await tapOn(tester, find.text('Log out'));
    await _waitFor(tester, find.text('Welcome back'));
    await typeInto(tester, sfField('Email'), email);
    await typeInto(tester, sfField('Password'), _newPassword);
    await tapOn(tester, find.text('Log in'));
    await _waitFor(tester, find.byType(StudentShell));
    await _openProfileTab(tester);
    await _waitFor(tester, find.text('Renamed Tester'));

    // Appearance: Dark applies at once.
    await tapOn(tester, find.bySemanticsLabel(RegExp('^Appearance')));
    await tapOn(tester, find.text('Dark'));
    await _waitFor(tester, find.bySemanticsLabel('Appearance, Dark'));
    final context = tester.element(find.text('Edit profile'));
    expect(Theme.of(context).brightness, Brightness.dark);

    // FAQ: served by GET /v1/faq, a category header and its entry show.
    await tapOn(tester, find.text('FAQ'));
    await _waitFor(tester, find.text(_seededFaqCategory));
    await _waitFor(tester, find.text(_seededFaqQuestion));
    await tapOn(tester, find.text(_seededFaqQuestion));
  });
}

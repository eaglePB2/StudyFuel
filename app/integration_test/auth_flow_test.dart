import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';
import 'package:studyfuel/main.dart' as app;

import 'support/helpers.dart';

const _password = 'Passw0rd!x';
const _newPassword = 'NewPassw0rd!y';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P2 auth flow against the real backend', (tester) async {
    // Start logged out regardless of what a previous run left on the device.
    await const SecureTokenStore().clear();

    final email =
        'it${DateTime.now().millisecondsSinceEpoch}@student.example.edu';
    final seenMail = <String>{};

    await app.main();
    await pumpUntilFound(tester, find.text('Welcome back'));

    // Login -> Register.
    await tapOn(tester, find.text('Create account'));
    await pumpUntilFound(tester, find.text('Create your account'));

    await typeInto(tester, sfField('Full name'), 'Integration Tester');
    await typeInto(tester, sfField('University email'), email);
    await typeInto(tester, sfField('Phone number'), '012-345 6789');
    await typeInto(tester, sfField('Password'), _password);
    await typeInto(tester, sfField('Confirm password'), _password);
    await tapOn(tester, find.text('Create account'));

    // Registered, unverified -> Verify screen.
    await pumpUntilFound(tester, find.text('Check your email'));

    final verifyCode = await awaitCode(email, seenMail);
    await tester.enterText(codeField(), verifyCode);
    await tester.pump();

    // Verified -> student shell.
    await pumpUntilFound(tester, find.byType(StudentShell));

    // Logout via Profile.
    await tapOn(tester, find.text('Profile'));
    await pumpUntilFound(tester, find.text('Log out'));
    await tapOn(tester, find.text('Log out'));
    await pumpUntilFound(tester, find.text('Welcome back'));

    // Forgot password.
    await tapOn(tester, find.text('Forgot password?'));
    await pumpUntilFound(tester, find.text('Reset your password'));
    await typeInto(tester, sfField('Email'), email);
    await tapOn(tester, find.text('Send code'));
    await pumpUntilFound(tester, find.text('Choose a new password'));
    expect(
      find.text('If an account exists, we sent a code to your email.'),
      findsOneWidget,
    );

    final resetCode = await awaitCode(email, seenMail);
    await tester.enterText(codeField(), resetCode);
    await tester.pump();
    await typeInto(tester, sfField('New password'), _newPassword);
    await typeInto(tester, sfField('Confirm new password'), _newPassword);
    await tapOn(tester, find.text('Reset password'));

    // Back at login with the success message.
    await pumpUntilFound(tester, find.text('Password updated. Log in.'));
    // Let the Forgot/Reset pages finish animating out so only Login's
    // fields remain in the tree.
    await pumpUntilGone(tester, find.text('Choose a new password'));
    expect(find.text('Welcome back'), findsOneWidget);

    // Old password no longer works.
    await typeInto(tester, sfField('Email'), email);
    await typeInto(tester, sfField('Password'), _password);
    await tapOn(tester, find.text('Log in'));
    await pumpUntilFound(
      tester,
      find.text('Wrong email or password. Please try again.'),
    );

    // New password works.
    await typeInto(tester, sfField('Password'), _newPassword);
    await tapOn(tester, find.text('Log in'));
    await pumpUntilFound(tester, find.byType(StudentShell));
  });
}

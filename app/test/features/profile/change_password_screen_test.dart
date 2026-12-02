import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/profile/change_password_screen.dart';

import '../../support/profile_harness.dart';

Future<FakeProfileRepo> _open(WidgetTester t, [FakeProfileRepo? repo]) async {
  final r = repo ?? FakeProfileRepo();
  await openPage(t, await pumpProfile(t, r), Routes.studentProfilePassword);
  return r;
}

Future<void> _fill(
  WidgetTester t, {
  String current = 'Passw0rd!x',
  String password = 'NewPassw0rd',
  String? confirm,
}) async {
  await typeIn(t, 'Current password', current);
  await typeIn(t, 'New password', password);
  await typeIn(t, 'Confirm new password', confirm ?? password);
}

Future<void> _submit(WidgetTester t) =>
    tapAndWait(t, find.byType(SfButton));

void main() {
  testWidgets('empty form asks for the passwords, sends nothing', (t) async {
    final repo = await _open(t);
    await _submit(t);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(find.text('Enter a password.'), findsOneWidget);
    expect(repo.calls, isNot(contains('password')));
  });

  testWidgets('mismatching confirmation is rejected', (t) async {
    final repo = await _open(t);
    await _fill(t, confirm: 'Different1');
    await _submit(t);
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(repo.calls, isNot(contains('password')));
  });

  testWidgets('a weak new password is rejected (short, then no digit)', (t) async {
    final repo = await _open(t);
    await _fill(t, password: 'Ab1');
    await _submit(t);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);

    await _fill(t, password: 'onlyletters');
    await _submit(t);
    expect(
      find.text('Include at least one letter and one number.'),
      findsOneWidget,
    );
    expect(repo.calls, isNot(contains('password')));
  });

  testWidgets('wrong current password (422) shows under that field', (t) async {
    final repo = FakeProfileRepo()
      ..onPassword = (_, _, _) async => throw const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'current_password': ['The password is incorrect.'],
        },
      );
    await _open(t, repo);
    await _fill(t);
    await _submit(t);
    expect(find.text('The password is incorrect.'), findsOneWidget);
  });

  testWidgets('success sends the three fields, says other devices were '
      'signed out and stays signed in', (t) async {
    String? sent;
    final repo = FakeProfileRepo()
      ..onPassword = (c, p, q) async => sent = '$c|$p|$q';
    await _open(t, repo);
    await _fill(t);
    await _submit(t);
    expect(sent, 'Passw0rd!x|NewPassw0rd|NewPassw0rd');
    expect(find.text(ChangePasswordScreen.doneMessage), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget); // back on the profile
    expect(containerOf(t).read(sessionProvider), isA<SessionSignedIn>());
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/data/user.dart';

import '../../support/profile_fixtures.dart';

import '../../support/profile_harness.dart';

Future<FakeProfileRepo> _open(WidgetTester t, [FakeProfileRepo? repo]) async {
  final r = repo ?? FakeProfileRepo();
  await openPage(t, await pumpProfile(t, r), Routes.studentProfileEdit);
  return r;
}

Future<void> _save(WidgetTester t) => tapAndWait(t, find.text('Save'));

void main() {
  testWidgets('leaving mid-save still updates the session name and phone', (t) async {
    final gate = Completer<User>();
    final repo = FakeProfileRepo()..onUpdate = (_, _) => gate.future;
    final router = await pumpProfile(t, repo);
    await openPage(t, router, Routes.studentProfileEdit);
    await typeIn(t, 'Name', 'New Name');
    await t.tap(find.text('Save'));
    await t.pump();
    router.pop();
    await pumpTransition(t);
    gate.complete(profileUser(name: 'New Name', phone: '+60111111111'));
    await pumpTransition(t);
    expect(sessionUser(t)!.name, 'New Name');
    expect(sessionUser(t)!.phone, '+60111111111');
    expect(t.takeException(), isNull);
  });

  testWidgets('starts with the current name and phone; email is read-only', (t) async {
    await _open(t);
    expect(find.text('Aina Rahman'), findsOneWidget);
    expect(find.text('+60123456789'), findsOneWidget);
    expect(find.text('aina@student.example.edu'), findsOneWidget);
    expect(t.widget<TextField>(fieldOf('Email')).enabled, isFalse);
  });

  testWidgets('empty name is rejected without a request', (t) async {
    final repo = await _open(t);
    await typeIn(t, 'Name', '  ');
    await _save(t);
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);
  });

  testWidgets('name over 100 characters is rejected', (t) async {
    final repo = await _open(t);
    await typeIn(t, 'Name', 'a' * 101);
    await _save(t);
    expect(find.text('Name can be at most 100 characters.'), findsOneWidget);
    expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);
  });

  testWidgets('a bad phone is rejected', (t) async {
    final repo = await _open(t);
    await typeIn(t, 'Phone', '12345');
    await _save(t);
    expect(find.textContaining('Malaysian mobile number'), findsOneWidget);
    expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);
  });

  testWidgets('an empty phone is sent as null', (t) async {
    final repo = await _open(t);
    await typeIn(t, 'Phone', '');
    await _save(t);
    expect(repo.calls, contains('update Aina Rahman null'));
  });

  testWidgets('a typed phone is sent in E.164 form, name trimmed', (t) async {
    final repo = await _open(t);
    await typeIn(t, 'Name', '  Nur Aina ');
    await typeIn(t, 'Phone', '012-987 6543');
    await _save(t);
    expect(repo.calls, contains('update Nur Aina +60129876543'));
  });

  testWidgets('success updates the session user, pops and confirms', (t) async {
    await _open(t);
    await typeIn(t, 'Name', 'Nur Aina');
    await _save(t);
    expect(sessionUser(t)!.name, 'Nur Aina');
    expect(find.text('Edit profile'), findsNWidgets(1)); // the row, not the page
    expect(find.text('Nur Aina'), findsOneWidget); // profile header
    expect(find.text('Profile saved'), findsOneWidget);
  });

  testWidgets('server 422 shows under the fields', (t) async {
    final repo = FakeProfileRepo()
      ..onUpdate = (_, _) async => throw const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'name': ['Name is taken.'],
          'phone': ['Phone is invalid.'],
        },
      );
    await _open(t, repo);
    await _save(t);
    expect(find.text('Name is taken.'), findsOneWidget);
    expect(find.text('Phone is invalid.'), findsOneWidget);
    expect(find.byType(SfInlineBanner), findsNothing);
  });

  testWidgets('a generic error shows in the banner and the form stays', (t) async {
    final repo = FakeProfileRepo()
      ..onUpdate = (_, _) async => throw const ApiNetworkException();
    await _open(t, repo);
    await _save(t);
    expect(find.byType(SfInlineBanner), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}

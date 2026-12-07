import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/profile/data/faq.dart';
import 'package:studyfuel/features/profile/data/faq_repository.dart';

import '../../support/cart_support.dart' show testPrefs;
import '../../support/profile_harness.dart';

void main() {
  testWidgets('header: initials, name, email, loaded stats line', (t) async {
    await pumpProfile(t, FakeProfileRepo());
    expect(find.text('AR'), findsOneWidget);
    expect(find.text('Aina Rahman'), findsOneWidget);
    expect(find.text('aina@student.example.edu'), findsOneWidget);
    expect(
      find.text('7 orders collected · Member since Nov 2026'),
      findsOneWidget,
    );
  });

  testWidgets('stats loading shows a skeleton, not text', (t) async {
    final gate = Completer<void>();
    final repo = FakeProfileRepo()
      ..onStats = () async {
        await gate.future;
        throw const ApiNetworkException();
      };
    await pumpProfile(t, repo);
    expect(find.byType(SfSkeleton), findsOneWidget);
    expect(find.textContaining('collected'), findsNothing);
    gate.complete();
  });

  testWidgets('stats failure shows nothing and the header stays', (t) async {
    final repo = FakeProfileRepo()
      ..onStats = () async => throw const ApiNetworkException();
    await pumpProfile(t, repo);
    expect(find.byType(SfSkeleton), findsNothing);
    expect(find.textContaining('collected'), findsNothing);
    expect(find.text('Aina Rahman'), findsOneWidget);
  });

  testWidgets('rows: edit, password, appearance with value, FAQ, log out', (t) async {
    await pumpProfile(t, FakeProfileRepo());
    for (final label in ['Edit profile', 'Change password', 'FAQ', 'Log out']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Appearance, System default'), findsOneWidget);
  });

  testWidgets('rows open their pages', (t) async {
    final faq = FakeFaqRepo(
      await testPrefs(),
      () async => [
        const FaqCategory(
          id: 1,
          name: 'Basics',
          entries: [FaqEntry(id: 1, question: 'What is Studyfuel?', answer: 'A')],
        ),
      ],
    );
    await pumpProfile(
      t,
      FakeProfileRepo(),
      overrides: [faqRepositoryProvider.overrideWithValue(faq)],
    );
    await tapAndWait(t, find.text('FAQ'));
    expect(find.text('What is Studyfuel?'), findsOneWidget);
  });

  testWidgets('Log out signs the session out', (t) async {
    await pumpProfile(t, FakeProfileRepo());
    await tapAndWait(t, find.text('Log out'));
    expect(containerOf(t).read(sessionProvider), isA<SessionSignedOut>());
  });

  testWidgets('avatar is one labelled button', (t) async {
    final handle = t.ensureSemantics();
    await pumpProfile(t, FakeProfileRepo());
    expect(
      t.getSemantics(find.byType(SfAvatar)),
      matchesSemantics(
        label: 'Profile photo. Double tap to change it.',
        isButton: true,
        isImage: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}

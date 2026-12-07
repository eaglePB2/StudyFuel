import 'dart:async';
import 'dart:convert';

import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/profile/data/faq.dart';
import 'package:studyfuel/features/profile/data/faq_repository.dart';

import '../../support/cart_support.dart' show testPrefs;
import '../../support/profile_harness.dart';

Map<String, dynamic> _body(String question, {String category = 'Ordering'}) => {
  'data': [
    {
      'id': 1,
      'name': category,
      'entries': [
        {'id': 4, 'question': question, 'answer': 'Answer to $question'},
        {'id': 5, 'question': 'Second $question', 'answer': 'More'},
      ],
    },
    {
      'id': 2,
      'name': 'Payment',
      'entries': [
        {'id': 6, 'question': 'Pay how?', 'answer': 'PayPal'},
      ],
    },
  ],
};

List<FaqCategory> _parse(Map<String, dynamic> b) => FaqCategory.listFromBody(b);

Future<FakeFaqRepo> _open(
  WidgetTester t, {
  Map<String, Object> prefs = const {},
  Future<List<FaqCategory>> Function()? onFetch,
  double textScale = 1.0,
  Size size = tall,
}) async {
  final repo = FakeFaqRepo(await testPrefs(prefs), onFetch ?? () async => []);
  final router = await pumpProfile(
    t,
    FakeProfileRepo(),
    size: size,
    textScale: textScale,
    overrides: [faqRepositoryProvider.overrideWithValue(repo)],
  );
  await openPage(t, router, Routes.studentProfileFaq);
  return repo;
}

String _cached(Map<String, dynamic> b) => jsonEncode(b);

void main() {
  test('FaqCategory parses the API body', () {
    final c = _parse(_body('How?')).first;
    expect(c.name, 'Ordering');
    expect(c.entries.map((e) => e.question), ['How?', 'Second How?']);
  });

  testWidgets('loading shows a labelled spinner', (t) async {
    final gate = Completer<List<FaqCategory>>();
    await _open(t, onFetch: () => gate.future);
    expect(find.bySemanticsLabel('Loading FAQ'), findsOneWidget);
    gate.complete(_parse(_body('How?')));
    await t.pumpAndSettle();
    expect(find.text('How?'), findsOneWidget);
  });

  testWidgets('loaded: a header per category, rows collapsed, tap expands', (
    t,
  ) async {
    await _open(t, onFetch: () async => _parse(_body('How?')));
    expect(find.text('Ordering'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('How?'), findsOneWidget);
    expect(find.text('Answer to How?'), findsNothing);
    await tapAndWait(t, find.text('How?'));
    expect(find.text('Answer to How?'), findsOneWidget);
    expect(find.text('PayPal'), findsNothing);
  });

  testWidgets('error shows Try again, which refetches', (t) async {
    var fail = true;
    final repo = await _open(
      t,
      onFetch: () async {
        if (fail) throw const ApiNetworkException();
        return _parse(_body('How?'));
      },
    );
    expect(find.text('Try again'), findsOneWidget);
    fail = false;
    await tapAndWait(t, find.text('Try again'));
    expect(find.text('How?'), findsOneWidget);
    expect(repo.fetches, 2);
  });

  testWidgets('cached copy shows at once, then the fresh one replaces it', (
    t,
  ) async {
    final gate = Completer<List<FaqCategory>>();
    await _open(
      t,
      prefs: {FaqRepository.cacheKey: _cached(_body('Old?'))},
      onFetch: () => gate.future,
    );
    expect(find.text('Old?'), findsOneWidget);
    gate.complete(_parse(_body('New?')));
    await t.pumpAndSettle();
    expect(find.text('New?'), findsOneWidget);
    expect(find.text('Old?'), findsNothing);
  });

  testWidgets('a failed refresh keeps the cached copy, no error', (t) async {
    await _open(
      t,
      prefs: {FaqRepository.cacheKey: _cached(_body('Old?'))},
      onFetch: () async => throw const ApiNetworkException(),
    );
    expect(find.text('Old?'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('an unreadable cache is ignored', (t) async {
    await _open(
      t,
      prefs: {FaqRepository.cacheKey: 'not json'},
      onFetch: () async => _parse(_body('New?')),
    );
    expect(find.text('New?'), findsOneWidget);
  });

  testWidgets('no overflow at 200% text with every entry open', (t) async {
    await _open(
      t,
      onFetch: () async => _parse(_body('How?')),
      textScale: 2.0,
      size: const Size(360, 9000),
    );
    for (final q in ['How?', 'Second How?', 'Pay how?']) {
      await tapAndWait(t, find.text(q));
    }
    expect(t.takeException(), isNull);
  });
}

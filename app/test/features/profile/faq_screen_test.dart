import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/profile/faq_data.dart';

import '../../support/profile_harness.dart';

Future<void> _openFaq(WidgetTester t, {double textScale = 1.0, Size size = tall}) async {
  final router = await pumpProfile(
    t,
    FakeProfileRepo(),
    size: size,
    textScale: textScale,
  );
  await openPage(t, router, Routes.studentProfileFaq);
}

void main() {
  test('faq_data: 7 entries, no duplicate or empty questions', () {
    expect(faqEntries, hasLength(7));
    final questions = faqEntries.map((e) => e.question).toList();
    expect(questions.toSet(), hasLength(questions.length));
    expect(faqEntries.every((e) => e.answer.trim().isNotEmpty), isTrue);
  });

  testWidgets('every question renders, answers start collapsed', (t) async {
    await _openFaq(t);
    for (final e in faqEntries) {
      expect(find.text(e.question), findsOneWidget);
      expect(find.text(e.answer), findsNothing);
    }
  });

  testWidgets('tapping a question expands its answer only', (t) async {
    await _openFaq(t);
    final first = faqEntries.first;
    await tapAndWait(t, find.text(first.question));
    expect(find.text(first.answer), findsOneWidget);
    expect(find.text(faqEntries.last.answer), findsNothing);
  });

  testWidgets('no overflow at 200% text with every entry open', (t) async {
    await _openFaq(t, textScale: 2.0, size: const Size(360, 9000));
    for (final e in faqEntries) {
      await tapAndWait(t, find.text(e.question));
    }
    expect(t.takeException(), isNull);
  });
}

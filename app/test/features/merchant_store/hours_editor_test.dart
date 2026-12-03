import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/data/merchant_hours.dart';
import 'package:studyfuel/features/merchant_store/hours_draft.dart';

import '../../support/partner_menu_harness.dart' show pumpMore, tapKey;
import '../../support/partner_store_harness.dart';

/// Opens the editor from the Store tab, as a merchant does.
Future<FakePartnerStoreRepo> _open(
  WidgetTester t, {
  List<Map<String, dynamic>>? hours,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final repo = FakePartnerStoreRepo(storeOf(hours: hours));
  await pumpStore(t, repo, textScale: textScale, themeMode: themeMode);
  await tapKey(t, 'store-hours-row');
  return repo;
}

Finder _day(int weekday) => find.byKey(Key('hours-day-$weekday'));

Finder _inDay(int weekday, Finder what) =>
    find.descendant(of: _day(weekday), matching: what);

Future<void> _toggleOpen(WidgetTester t, int weekday) async {
  await t.ensureVisible(find.byKey(Key('hours-open-$weekday')));
  await t.tap(find.byKey(Key('hours-open-$weekday')));
  await t.pump();
}

Future<void> _toggleBreak(WidgetTester t, int weekday) async {
  await t.ensureVisible(find.byKey(Key('hours-break-$weekday')));
  await t.tap(find.byKey(Key('hours-break-$weekday')));
  await t.pump();
}

/// Taps the time [shown] on the [weekday] card, types [h]:[m] in the picker.
Future<void> _setTime(
  WidgetTester t,
  int weekday,
  String shown,
  int h,
  int m,
) async {
  final field = _inDay(weekday, find.text(shown));
  await t.ensureVisible(field);
  await t.tap(field);
  await pumpMore(t);
  await t.tap(find.byIcon(Icons.keyboard_outlined));
  await pumpMore(t);
  final inputs = find.byType(TextField);
  await t.enterText(inputs.at(0), '$h');
  await t.enterText(inputs.at(1), '$m');
  await t.tap(find.text('OK'));
  await pumpMore(t);
}

Future<void> _save(WidgetTester t) => tapKey(t, 'hours-save');

void main() {
  group('rules (validateDay)', () {
    String? hours({int opens = 480, int closes = 1020, int? bs, int? be}) =>
        validateDay(
          opens: opens,
          closes: closes,
          breakStarts: bs,
          breakEnds: be,
        ).hours;

    String? brk({int opens = 480, int closes = 1020, int? bs, int? be}) =>
        validateDay(
          opens: opens,
          closes: closes,
          breakStarts: bs,
          breakEnds: be,
        ).breakRange;

    test('opens must be before closes', () {
      expect(hours(), isNull);
      expect(hours(opens: 1020), isNotNull);
      expect(hours(opens: 1100), isNotNull);
    });

    test('a break has both times or neither', () {
      expect(brk(), isNull);
      expect(brk(bs: 780, be: 840), isNull);
      expect(brk(bs: 780), isNotNull);
      expect(brk(be: 840), isNotNull);
    });

    test('opens < break start < break end < closes', () {
      expect(brk(bs: 480, be: 840), isNotNull); // starts at opening
      expect(brk(bs: 420, be: 840), isNotNull); // starts before opening
      expect(brk(bs: 780, be: 780), isNotNull); // empty break
      expect(brk(bs: 840, be: 780), isNotNull); // backwards
      expect(brk(bs: 780, be: 1020), isNotNull); // ends at closing
      expect(brk(bs: 780, be: 1100), isNotNull); // ends after closing
      expect(brk(bs: 481, be: 1019), isNull);
    });

    test('times are HH:MM, 24 hour', () {
      expect(hm(0), '00:00');
      expect(hm(8 * 60 + 5), '08:05');
      expect(hm(23 * 60 + 59), '23:59');
      expect(parseHm('08:00'), 480);
      expect(parseHm('17:30:00'), 1050);
    });

    test('weekday drafts: at most 7, unique, open days only', () {
      final drafts = draftsFrom(const [
        MerchantHours(weekday: 3, opensAt: '09:00', closesAt: '12:00'),
      ]);
      expect(drafts, hasLength(7));
      expect(drafts.where((d) => d.open), hasLength(1));
      expect(drafts[2].toJson(3), {
        'weekday': 3,
        'opens_at': '09:00',
        'closes_at': '12:00',
        'break_starts_at': null,
        'break_ends_at': null,
      });
    });

    test('summary groups runs of equal days', () {
      expect(
        hoursSummary([
          for (var d = 1; d <= 5; d++)
            const MerchantHours(
              weekday: 1,
              opensAt: '08:00',
              closesAt: '17:00',
            ).copyDay(d),
        ]),
        'Mon–Fri 08:00–17:00 · Sat–Sun closed',
      );
      expect(hoursSummary(const []), 'Closed every day');
    });
  });

  group('editor', () {
    testWidgets('seven rows Monday to Sunday with Open switches', (t) async {
      await _open(t);
      for (var d = 1; d <= 7; d++) {
        await t.ensureVisible(_day(d));
        expect(_day(d), findsOneWidget);
        expect(find.byKey(Key('hours-open-$d')), findsOneWidget);
      }
      final names = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      for (final n in names) {
        expect(find.text(n), findsOneWidget);
      }
      // Mon-Fri open, Sat and Sun collapse to "Closed".
      expect(_inDay(6, find.text('Closed')), findsOneWidget);
      expect(_inDay(7, find.text('Closed')), findsOneWidget);
      expect(_inDay(1, find.text('Opens')), findsOneWidget);
      expect(_inDay(1, find.text('08:00')), findsOneWidget);
      expect(_inDay(1, find.text('17:00')), findsOneWidget);
      expect(_inDay(6, find.text('Opens')), findsNothing);
    });

    testWidgets('switches and pickers have accessible names', (t) async {
      final handle = t.ensureSemantics();
      await _open(t);
      expect(find.bySemanticsLabel('Monday open'), findsOneWidget);
      expect(find.bySemanticsLabel('Monday opens 08:00'), findsOneWidget);
      expect(find.bySemanticsLabel('Monday closes 17:00'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('opening a day starts at 08:00-17:00 without a break; saved', (
      t,
    ) async {
      final repo = await _open(t);
      await _toggleOpen(t, 6);
      expect(_inDay(6, find.text('08:00')), findsOneWidget);
      expect(_inDay(6, find.text('17:00')), findsOneWidget);
      expect(_inDay(6, find.text('Break starts')), findsNothing);
      await _save(t);
      expect(repo.hoursSent.single, [
        for (var d = 1; d <= 5; d++) hoursJson(d),
        hoursJson(6),
      ]);
      // Times are strings, break fields null.
      expect(repo.hoursSent.single.last['opens_at'], '08:00');
      expect(repo.hoursSent.single.last['break_starts_at'], isNull);
    });

    testWidgets('a break adds two pickers and is sent as HH:MM', (t) async {
      final repo = await _open(t);
      await _toggleBreak(t, 1);
      expect(_inDay(1, find.text('Break starts')), findsOneWidget);
      expect(_inDay(1, find.text('13:00')), findsOneWidget);
      expect(_inDay(1, find.text('14:00')), findsOneWidget);
      await _save(t);
      expect(
        repo.hoursSent.single.first,
        hoursJson(1, breakStarts: '13:00', breakEnds: '14:00'),
      );
    });

    testWidgets('a break switched off sends null break times', (t) async {
      final repo = await _open(
        t,
        hours: [hoursJson(1, breakStarts: '12:00', breakEnds: '13:00')],
      );
      expect(_inDay(1, find.text('12:00')), findsOneWidget);
      await _toggleBreak(t, 1);
      await _save(t);
      expect(repo.hoursSent.single, [hoursJson(1)]);
    });

    testWidgets('the 24 hour picker sets a time', (t) async {
      final repo = await _open(t);
      await _setTime(t, 1, '17:00', 18, 30);
      expect(_inDay(1, find.text('18:30')), findsOneWidget);
      await _save(t);
      expect(repo.hoursSent.single.first['closes_at'], '18:30');
    });

    group('client checks block the save and show the message', () {
      testWidgets('opens is not before closes', (t) async {
        final repo = await _open(t);
        await _setTime(t, 2, '08:00', 18, 0);
        await _save(t);
        expect(repo.hoursSent, isEmpty);
        expect(
          _inDay(2, find.text('Opens must be before closes.')),
          findsOneWidget,
        );
        // Only the offending row complains.
        expect(find.text('Opens must be before closes.'), findsOneWidget);
      });

      testWidgets('break starts at or before opening', (t) async {
        final repo = await _open(t);
        await _toggleBreak(t, 3);
        await _setTime(t, 3, '13:00', 7, 0);
        await _save(t);
        expect(repo.hoursSent, isEmpty);
        expect(
          _inDay(
            3,
            find.text('Break must fall between opening and closing time.'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('break ends before it starts', (t) async {
        final repo = await _open(t);
        await _toggleBreak(t, 3);
        await _setTime(t, 3, '14:00', 12, 0);
        await _save(t);
        expect(repo.hoursSent, isEmpty);
        expect(
          _inDay(3, find.text('Break must start before it ends.')),
          findsOneWidget,
        );
      });

      testWidgets('break ends at or after closing', (t) async {
        final repo = await _open(t);
        await _toggleBreak(t, 3);
        await _setTime(t, 3, '14:00', 17, 0);
        await _save(t);
        expect(repo.hoursSent, isEmpty);
        expect(
          _inDay(
            3,
            find.text('Break must fall between opening and closing time.'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('an error clears when that day is edited', (t) async {
        await _open(t);
        await _setTime(t, 2, '08:00', 18, 0);
        await _save(t);
        expect(find.text('Opens must be before closes.'), findsOneWidget);
        await _setTime(t, 2, '18:00', 9, 0);
        expect(find.text('Opens must be before closes.'), findsNothing);
      });

      testWidgets('the first error row is scrolled into view', (t) async {
        final repo = await _open(t);
        // Sunday: open it, then make it invalid. Row is far below the top.
        await _toggleOpen(t, 7);
        await _setTime(t, 7, '08:00', 18, 0);
        await t.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 3000),
        );
        await t.pump();
        await _save(t);
        expect(repo.hoursSent, isEmpty);
        expect(
          _inDay(7, find.text('Opens must be before closes.')).hitTestable(),
          findsOneWidget,
        );
      });
    });

    group('copy to all weekdays', () {
      testWidgets('copies Monday to Tuesday-Friday, not the weekend', (
        t,
      ) async {
        final repo = await _open(
          t,
          hours: [
            hoursJson(
              1,
              opens: '09:00',
              closes: '15:00',
              breakStarts: '12:00',
              breakEnds: '12:30',
            ),
            hoursJson(6, opens: '10:00', closes: '12:00'),
          ],
        );
        expect(_inDay(2, find.text('Closed')), findsOneWidget);
        await t.tap(find.byKey(const Key('hours-copy-weekdays')));
        await pumpMore(t);
        expect(find.text('Copied Monday to Tuesday–Friday'), findsOneWidget);
        for (var d = 2; d <= 5; d++) {
          await t.ensureVisible(_day(d));
          expect(_inDay(d, find.text('09:00')), findsOneWidget);
          expect(_inDay(d, find.text('12:30')), findsOneWidget);
        }
        await _save(t);
        final copy = hoursJson(
          1,
          opens: '09:00',
          closes: '15:00',
          breakStarts: '12:00',
          breakEnds: '12:30',
        );
        expect(repo.hoursSent.single, [
          for (var d = 1; d <= 5; d++) {...copy, 'weekday': d},
          hoursJson(6, opens: '10:00', closes: '12:00'),
        ]);
      });

      testWidgets('is offered on Monday only, and only while Monday is open', (
        t,
      ) async {
        await _open(t);
        expect(find.byKey(const Key('hours-copy-weekdays')), findsOneWidget);
        expect(
          find.descendant(
            of: _day(2),
            matching: find.byKey(const Key('hours-copy-weekdays')),
          ),
          findsNothing,
        );
        await _toggleOpen(t, 1);
        expect(find.byKey(const Key('hours-copy-weekdays')), findsNothing);
      });
    });

    group('closing every day', () {
      Future<void> closeAll(WidgetTester t) async {
        for (var d = 1; d <= 5; d++) {
          await _toggleOpen(t, d);
        }
      }

      testWidgets('asks first; Cancel sends nothing', (t) async {
        final repo = await _open(t);
        await closeAll(t);
        await _save(t);
        expect(find.text('Close every day?'), findsOneWidget);
        expect(
          find.text('Students will see your stall as closed all week.'),
          findsOneWidget,
        );
        await t.tap(find.text('Cancel'));
        await pumpMore(t);
        expect(repo.hoursSent, isEmpty);
        expect(find.text('Save hours'), findsOneWidget);
      });

      testWidgets('Save anyway sends [] and leaves with a snackbar', (t) async {
        final repo = await _open(t);
        await closeAll(t);
        await _save(t);
        await tapKey(t, 'hours-empty-confirm');
        expect(repo.hoursSent, [<Map<String, dynamic>>[]]);
        expect(find.text('Hours saved'), findsOneWidget);
        expect(find.text('Save hours'), findsNothing);
        expect(find.text('Closed every day'), findsOneWidget);
      });
    });

    group('server errors', () {
      testWidgets('hours.N.field goes to the Nth sent day, not the Nth row', (
        t,
      ) async {
        // Open days: Mon, Wed, Fri. hours.1 is Wednesday.
        final repo = await _open(
          t,
          hours: [
            hoursJson(1),
            hoursJson(3),
            hoursJson(5, breakStarts: '12:00', breakEnds: '13:00'),
          ],
        );
        repo.failWith = const ApiValidationException(
          'Invalid',
          fieldErrors: {
            'hours.1.closes_at': ['The closing time must be after opening.'],
            'hours.2.break_starts_at': ['The break must be inside the day.'],
          },
        );
        await _save(t);
        expect(
          _inDay(3, find.text('The closing time must be after opening.')),
          findsOneWidget,
        );
        expect(
          _inDay(5, find.text('The break must be inside the day.')),
          findsOneWidget,
        );
        expect(_inDay(1, find.byIcon(Icons.error_outline)), findsNothing);
        expect(_inDay(2, find.byIcon(Icons.error_outline)), findsNothing);
        // Still on the editor.
        expect(find.text('Save hours'), findsOneWidget);
      });

      testWidgets('an error with no row (or a failure) becomes the banner', (
        t,
      ) async {
        final repo = await _open(t);
        repo.failWith = const ApiValidationException(
          'Invalid',
          fieldErrors: {
            'hours': ['Too many entries.'],
          },
        );
        await _save(t);
        expect(find.text('Too many entries.'), findsOneWidget);
        repo.failWith = const ApiServerException(500);
        await _save(t);
        expect(find.textContaining('went wrong on our side'), findsOneWidget);
      });

      testWidgets('a retry after a failure succeeds', (t) async {
        final repo = await _open(t);
        repo.failWith = const ApiNetworkException();
        await _save(t);
        expect(find.byType(SfInlineBanner), findsOneWidget);
        await _save(t);
        expect(find.text('Save hours'), findsNothing);
        expect(repo.hoursSent, hasLength(2));
      });
    });

    group('leaving', () {
      testWidgets('success: Hours saved, back on the Store tab, summary new', (
        t,
      ) async {
        await _open(t);
        await _toggleOpen(t, 6);
        await _save(t);
        expect(find.text('Hours saved'), findsOneWidget);
        expect(find.text('Mon–Sat 08:00–17:00 · Sun closed'), findsOneWidget);
      });

      testWidgets('a clean Back leaves without asking', (t) async {
        await _open(t);
        await t.tap(find.byType(BackButton));
        await pumpMore(t);
        expect(find.text('Discard changes?'), findsNothing);
        expect(find.text('Save hours'), findsNothing);
      });

      testWidgets('a dirty Back asks; Cancel stays, Discard leaves', (t) async {
        final repo = await _open(t);
        await _toggleOpen(t, 6);
        await t.tap(find.byType(BackButton));
        await pumpMore(t);
        expect(find.text('Discard changes?'), findsOneWidget);
        await t.tap(find.text('Cancel'));
        await pumpMore(t);
        expect(find.text('Save hours'), findsOneWidget);
        await t.tap(find.byType(BackButton));
        await pumpMore(t);
        await tapKey(t, 'hours-discard-confirm');
        expect(find.text('Save hours'), findsNothing);
        expect(repo.hoursSent, isEmpty);
      });

      testWidgets('editing and undoing is clean again', (t) async {
        await _open(t);
        await _toggleOpen(t, 6);
        await _toggleOpen(t, 6);
        await t.tap(find.byType(BackButton));
        await pumpMore(t);
        expect(find.text('Discard changes?'), findsNothing);
      });
    });

    group('layout', () {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('200% text in $mode: every row fits, even with a break', (
          t,
        ) async {
          await _open(
            t,
            textScale: 2,
            themeMode: mode,
            hours: [
              for (var d = 1; d <= 7; d++)
                hoursJson(d, breakStarts: '12:00', breakEnds: '13:00'),
            ],
          );
          expect(t.takeException(), isNull);
          for (var d = 1; d <= 7; d++) {
            await t.ensureVisible(_day(d));
          }
          expect(t.takeException(), isNull);
        });
      }

      testWidgets('switches and time fields are 48 dp targets', (t) async {
        await _open(t);
        await t.ensureVisible(_day(1));
        expect(
          t.getSize(find.byKey(const Key('hours-open-1'))).height,
          greaterThanOrEqualTo(48),
        );
        expect(
          t.getSize(find.byKey(const Key('hours-break-1'))).height,
          greaterThanOrEqualTo(48),
        );
        final fields = find.descendant(
          of: find.byType(SfTimeRangeRow).first,
          matching: find.byType(InkWell),
        );
        for (final i in [0, 1]) {
          expect(t.getSize(fields.at(i)).height, greaterThanOrEqualTo(48));
        }
      });
    });
  });
}

extension on MerchantHours {
  MerchantHours copyDay(int weekday) => MerchantHours(
    weekday: weekday,
    opensAt: opensAt,
    closesAt: closesAt,
    breakStartsAt: breakStartsAt,
    breakEndsAt: breakEndsAt,
  );
}

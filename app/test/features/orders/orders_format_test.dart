import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 12);

  String ago(Duration d) => relativeDate(now.subtract(d), now);

  test('relativeDate picks the largest unit and pluralises', () {
    expect(ago(const Duration(seconds: 20)), 'Just now');
    expect(ago(const Duration(minutes: 1)), '1 minute ago');
    expect(ago(const Duration(minutes: 59)), '59 minutes ago');
    expect(ago(const Duration(hours: 1)), '1 hour ago');
    expect(ago(const Duration(hours: 23)), '23 hours ago');
    expect(ago(const Duration(days: 1)), '1 day ago');
    expect(ago(const Duration(days: 2)), '2 days ago');
    expect(ago(const Duration(days: 29)), '29 days ago');
    expect(ago(const Duration(days: 30)), '1 month ago');
    expect(ago(const Duration(days: 90)), '3 months ago');
    expect(ago(const Duration(days: 400)), '1 year ago');
  });

  test('a time in the future (clock skew) reads as just now', () {
    expect(relativeDate(now.add(const Duration(minutes: 5)), now), 'Just now');
  });

  test('slotTime shows campus time whatever zone the DateTime carries', () {
    // 12:30 at the stall (+08:00) is 04:30 UTC.
    expect(slotTime(DateTime.parse('2026-12-13T12:30:00+08:00')), '12:30');
    expect(slotTime(DateTime.utc(2026, 12, 13, 4, 30)), '12:30');
    expect(slotTime(DateTime.parse('2026-12-12T21:30:00-07:00')), '12:30');
    expect(slotTime(DateTime.utc(2026, 12, 13, 16, 5)), '00:05');
  });

  group('campus time labels', () {
    // Renders [fn] inside a MaterialApp and returns the label.
    Future<String> label(
      WidgetTester t,
      String Function(BuildContext) fn, {
      bool h24 = false,
    }) async {
      late String out;
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(alwaysUse24HourFormat: h24),
            child: Builder(
              builder: (c) {
                out = fn(c);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return out;
    }

    test('campusTime shifts any zone to +08:00 fields', () {
      expect(campusTime(DateTime.utc(2026, 12, 13, 4, 30)).hour, 12);
      expect(campusTime(DateTime.parse('2026-12-12T21:30:00-07:00')).hour, 12);
      expect(campusTime(DateTime.parse('2026-12-13T12:30:00+08:00')).hour, 12);
    });

    testWidgets('clockLabel is campus time for UTC and other zones', (t) async {
      final utc = DateTime.utc(2026, 12, 13, 4, 30);
      expect(await label(t, (c) => clockLabel(c, utc), h24: true), '12:30');
      final west = DateTime.parse('2026-12-12T21:30:00-07:00');
      expect(await label(t, (c) => clockLabel(c, west), h24: true), '12:30');
      expect(await label(t, (c) => clockLabel(c, utc)), '12:30 PM');
    });

    testWidgets('dateLabel rolls the date over at campus midnight', (t) async {
      // 16:00 UTC on the 13th is 00:00 on the 14th at the campus.
      final past = DateTime.utc(2026, 12, 13, 16);
      final before = DateTime.utc(2026, 12, 13, 15, 59);
      expect(await label(t, (c) => dateLabel(c, past)), 'Mon, Dec 14');
      expect(await label(t, (c) => dateLabel(c, before)), 'Sun, Dec 13');
      final west = DateTime.parse('2026-12-13T09:00:00-07:00');
      expect(await label(t, (c) => dateLabel(c, west)), 'Mon, Dec 14');
    });
  });

  test('spokenCode spells the code for a screen reader', () {
    expect(spokenCode('SF-7K3Q9P'), 'S F, 7, K, 3, Q, 9, P');
  });
}

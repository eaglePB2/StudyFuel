import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/merchant_orders/scanner/handover_result_sheet.dart';

void main() {
  // Renders handedOverLabel inside a MaterialApp (24h clock for stable text).
  Future<String> label(WidgetTester t, DateTime when, DateTime now) async {
    late String out;
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(alwaysUse24HourFormat: true),
          child: Builder(
            builder: (c) {
              out = handedOverLabel(c, when, now);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return out;
  }

  testWidgets('same campus day reads "today at"', (t) async {
    final when = DateTime.utc(2026, 12, 13, 4, 30); // 12:30 campus
    final now = DateTime.utc(2026, 12, 13, 6); // 14:00 campus
    expect(await label(t, when, now), 'today at 12:30');
  });

  testWidgets('same UTC day but different campus days is not today', (t) async {
    final when = DateTime.utc(2026, 12, 13, 15, 30); // 23:30 on the 13th
    final now = DateTime.utc(2026, 12, 13, 16, 30); // 00:30 on the 14th
    expect(await label(t, when, now), 'Sun, Dec 13, 23:30');
  });

  testWidgets('a -07:00 input is read in campus time', (t) async {
    final when = DateTime.parse(
      '2026-12-12T21:30:00-07:00',
    ); // 12:30 on the 13th
    final now = DateTime.utc(2026, 12, 13, 6);
    expect(await label(t, when, now), 'today at 12:30');
  });
}

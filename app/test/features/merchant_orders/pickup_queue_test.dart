import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';

import '../../support/partner_harness.dart';

// Local wall-clock ISO (no offset) so the test does not depend on the zone.
String _at(int h, int m) => DateTime(2026, 12, 13, h, m).toIso8601String();

void main() {
  testWidgets('a slotted order says Pickup 12:30, an ASAP order says ASAP', (
    t,
  ) async {
    final repo = FakePartnerRepo()
      ..onList = (scope, page) async => scope == OrdersScope.active
          ? partnerPage([
              partnerOrder(id: 1, pickupAt: _at(12, 30)),
              partnerOrder(id: 2),
            ])
          : partnerPage(const []);
    await pumpPartner(t, repo: repo);
    expect(find.text('Pickup 12:30'), findsOneWidget);
    expect(find.text('ASAP'), findsOneWidget);
  });

  testWidgets('the screen keeps the server order (no client re-sort)', (
    t,
  ) async {
    // Deliberately not sorted by slot or id: the server decides.
    final repo = FakePartnerRepo()
      ..onList = (scope, page) async => scope == OrdersScope.active
          ? partnerPage([
              partnerOrder(id: 7, pickupAt: _at(13, 0)),
              partnerOrder(id: 3),
              partnerOrder(id: 9, pickupAt: _at(12, 30)),
            ])
          : partnerPage(const []);
    await pumpPartner(t, repo: repo, size: const Size(360, 2400));
    double top(String code) => t.getTopLeft(find.text(code)).dy;
    expect(top('SF-000007'), lessThan(top('SF-000003')));
    expect(top('SF-000003'), lessThan(top('SF-000009')));
  });

  testWidgets('the pill is spoken with the order', (t) async {
    final handle = t.ensureSemantics();
    final repo = FakePartnerRepo()
      ..onList = (scope, page) async => scope == OrdersScope.active
          ? partnerPage([partnerOrder(id: 1, pickupAt: _at(12, 30))])
          : partnerPage(const []);
    await pumpPartner(t, repo: repo);
    expect(
      find.bySemanticsLabel(RegExp(r'1 Teh Tarik, Pickup 12:30')),
      findsOneWidget,
    );
    expect(find.byType(SfPartnerOrderCard), findsOneWidget);
    handle.dispose();
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/scanner/camera_access.dart';
import 'package:studyfuel/features/merchant_orders/scanner/merchant_scan_screen.dart';

import '../../support/browse_harness.dart';
import '../../support/partner_harness.dart';

Future<PartnerApp> _pumpScanner(
  WidgetTester t, {
  FakePartnerRepo? repo,
  FakeCameraAccess? access,
}) async {
  final app = await pumpPartner(
    t,
    home: const MerchantScanScreen(),
    repo: repo,
    access: access,
  );
  return app;
}

Finder _inSheet(String label) =>
    find.descendant(of: find.byType(SfResultSheet), matching: find.text(label));

Finder _type() => find.widgetWithText(SfButton, 'Type code instead');

Future<void> _typeCode(WidgetTester t, String text) async {
  await tapAndSettle(t, _type());
  await t.enterText(find.byType(TextField), text);
  await t.pump();
}

void main() {
  group('camera and permission', () {
    testWidgets('granted: the camera view is shown with its instruction', (
      t,
    ) async {
      final app = await _pumpScanner(t);
      expect(find.byKey(const Key('fake-camera')), findsOneWidget);
      expect(find.text("Scan the student's pickup QR"), findsOneWidget);
      expect(app.camera.isShown, isTrue);
    });

    testWidgets('Type code instead is always there and 56 dp high', (t) async {
      await _pumpScanner(t);
      expect(_type(), findsOneWidget);
      expect(
        t
            .getSize(
              find.descendant(of: _type(), matching: find.byType(FilledButton)),
            )
            .height,
        greaterThanOrEqualTo(56),
      );
    });

    testWidgets('not asked yet: rationale first, then the camera', (t) async {
      final access = FakeCameraAccess(initial: CameraStatus.denied);
      final app = await _pumpScanner(t, access: access);
      expect(
        find.text('StudyFuel uses the camera only to scan pickup codes.'),
        findsOneWidget,
      );
      expect(app.camera.isShown, isFalse);
      expect(_type(), findsOneWidget);

      await tapAndSettle(t, find.text('Allow camera'));
      expect(access.requests, 1);
      expect(app.camera.isShown, isTrue);
    });

    testWidgets('denied: explains, offers Allow camera again and typing', (
      t,
    ) async {
      final access = FakeCameraAccess(
        initial: CameraStatus.denied,
        afterRequest: CameraStatus.denied,
      );
      final app = await _pumpScanner(t, access: access);
      await tapAndSettle(t, find.text('Allow camera'));
      expect(find.textContaining('The camera is off'), findsOneWidget);
      expect(find.text('Allow camera'), findsOneWidget);
      expect(app.camera.isShown, isFalse);
      expect(_type(), findsOneWidget);
    });

    testWidgets('permanently denied: Open settings, never stuck', (t) async {
      final access = FakeCameraAccess(initial: CameraStatus.permanentlyDenied);
      final app = await _pumpScanner(t, access: access);
      expect(find.textContaining('Camera access is blocked'), findsOneWidget);
      await tapAndSettle(t, find.text('Open settings'));
      expect(access.settingsOpened, 1);

      // The cook can still hand over by typing.
      await _typeCode(t, 'SF-7K3Q9P');
      await tapAndSettle(t, find.text('Hand over'));
      expect(app.repo.handovers.single, (token: null, code: '7K3Q9P'));
    });

    testWidgets('coming back from settings with access grants the camera', (
      t,
    ) async {
      final access = FakeCameraAccess(initial: CameraStatus.permanentlyDenied);
      final app = await _pumpScanner(t, access: access);
      expect(app.camera.isShown, isFalse);
      access.initial = CameraStatus.granted;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(t);
      expect(app.camera.isShown, isTrue);
    });
  });

  group('scanning', () {
    testWidgets('a StudyFuel payload submits its token', (t) async {
      final app = await _pumpScanner(t);
      app.camera.scan('studyfuel:pickup:tok-abc');
      await pumpSheet(t);
      expect(app.repo.handovers.single, (token: 'tok-abc', code: null));
      expect(find.text('Handed over'), findsOneWidget);
    });

    testWidgets('another payload shows the inline message, then clears', (
      t,
    ) async {
      final app = await _pumpScanner(t);
      app.camera.scan('https://example.com');
      await t.pump();
      expect(find.text('Not a StudyFuel pickup code'), findsOneWidget);
      expect(app.repo.handovers, isEmpty);
      expect(app.camera.isShown, isTrue);

      // The same bad frame again does not spam anything.
      app.camera.scan('https://example.com');
      await t.pump();
      expect(find.text('Not a StudyFuel pickup code'), findsOneWidget);

      await t.pump(const Duration(seconds: 3));
      expect(find.text('Not a StudyFuel pickup code'), findsNothing);
      expect(find.text("Scan the student's pickup QR"), findsOneWidget);
    });

    testWidgets('a good code right after a bad one is still read', (t) async {
      final app = await _pumpScanner(t);
      app.camera.scan('junk');
      await t.pump();
      app.camera.scan('studyfuel:pickup:good');
      await pumpSheet(t);
      expect(app.repo.handovers.single.token, 'good');
    });

    testWidgets('repeated detections of one code submit once', (t) async {
      final gate = Completer<HandoverResult>();
      final repo = FakePartnerRepo()..onHandover = (token, code) => gate.future;
      final app = await _pumpScanner(t, repo: repo);
      app.camera.scan('studyfuel:pickup:tok');
      app.camera.scan('studyfuel:pickup:tok');
      await t.pump();
      app.camera.scan('studyfuel:pickup:tok');
      expect(repo.handovers, hasLength(1));
      gate.complete(HandedOver(partnerOrder(status: 'collected')));
      await pumpSheet(t);
    });
  });

  group('typed code', () {
    testWidgets('the field takes six characters after a fixed SF- label', (
      t,
    ) async {
      await _pumpScanner(t);
      await tapAndSettle(t, _type());
      expect(find.text('SF-'), findsOneWidget);
      // Hand over stays disabled until exactly six characters.
      Finder submit() => find.widgetWithText(SfButton, 'Hand over');
      expect(t.widget<SfButton>(submit()).onPressed, isNull);
      await t.enterText(find.byType(TextField), '7k3q9');
      await t.pump();
      expect(t.widget<SfButton>(submit()).onPressed, isNull);
      await t.enterText(find.byType(TextField), '7k3q9p');
      await t.pump();
      expect(t.widget<SfButton>(submit()).onPressed, isNotNull);
      expect(find.text('7K3Q9P'), findsOneWidget);
    });

    testWidgets('submits the six characters without SF-', (t) async {
      final app = await _pumpScanner(t);
      await _typeCode(t, '7k3q9p');
      await tapAndSettle(t, find.text('Hand over'));
      expect(app.repo.handovers.single, (token: null, code: '7K3Q9P'));
      expect(find.text('Handed over'), findsOneWidget);
    });

    testWidgets('a pasted SF-7K3Q9P is accepted', (t) async {
      final app = await _pumpScanner(t);
      await _typeCode(t, 'SF-7K3Q9P');
      await tapAndSettle(t, find.text('Hand over'));
      expect(app.repo.handovers.single.code, '7K3Q9P');
    });
  });

  group('result sheets', () {
    testWidgets('200: handed over with code, customer and items', (t) async {
      final app = await _pumpScanner(t);
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      expect(find.text('Handed over'), findsOneWidget);
      expect(find.text('SF-000501'), findsOneWidget);
      expect(find.text('Aina R.'), findsOneWidget);
      expect(find.text('2 x Nasi Lemak Ayam'), findsOneWidget);
      expect(find.text('1 x Teh Tarik'), findsOneWidget);
      expect(_inSheet('Scan next'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('already_collected: warning with the time', (t) async {
      final repo = FakePartnerRepo()
        ..onHandover = (token, code) async => AlreadyCollected(
          partnerOrder(
            status: 'collected',
            collectedAt: '2020-03-05T09:40:00+08:00',
          ),
        );
      final app = await _pumpScanner(t, repo: repo);
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      expect(find.textContaining('Already handed over'), findsOneWidget);
      // An old date is spelled out, not "today".
      expect(find.textContaining('Mar'), findsOneWidget);
      expect(find.text('SF-000501'), findsOneWidget);
      expect(find.text('Aina R.'), findsOneWidget);
    });

    testWidgets('already_collected without a time still says so', (t) async {
      final repo = FakePartnerRepo()
        ..onHandover = (token, code) async =>
            AlreadyCollected(partnerOrder(status: 'collected'));
      final app = await _pumpScanner(t, repo: repo);
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      expect(find.text('Already handed over'), findsOneWidget);
    });

    testWidgets('404: no order at your stall, Try again', (t) async {
      final repo = FakePartnerRepo()
        ..onHandover = (token, code) async => const HandoverNotFound();
      final app = await _pumpScanner(t, repo: repo);
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      expect(
        find.text('No order with that code at your stall'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('other errors: message and Retry that resubmits', (t) async {
      var fail = true;
      final repo = FakePartnerRepo()
        ..onHandover = (token, code) async {
          if (fail) throw const ApiNetworkException();
          return HandedOver(partnerOrder(status: 'collected'));
        };
      final app = await _pumpScanner(t, repo: repo);
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );

      fail = false;
      await tapAndSettle(t, find.text('Retry'));
      expect(repo.handovers, hasLength(2));
      expect(repo.handovers.last.token, 'tok');
      expect(find.text('Handed over'), findsOneWidget);
    });

    testWidgets('after a result the scanner stops until Scan next', (t) async {
      final app = await _pumpScanner(t);
      app.camera.scan('studyfuel:pickup:one');
      await pumpSheet(t);
      await tapAndSettle(t, _inSheet('Scan next'));
      expect(find.text('Ready for the next order'), findsNothing);
      expect(app.camera.isShown, isTrue);

      // A swipe-away leaves it stopped, with a button to go on.
      app.camera.scan('studyfuel:pickup:two');
      await pumpSheet(t);
      await t.tapAt(const Offset(180, 20));
      await pumpSheet(t);
      expect(find.text('Ready for the next order'), findsOneWidget);
      expect(find.byKey(const Key('fake-camera')), findsNothing);
      await tapAndSettle(t, find.text('Scan next'));
      expect(find.byKey(const Key('fake-camera')), findsOneWidget);
      expect(app.repo.handovers.map((h) => h.token), ['one', 'two']);
    });

    testWidgets('Done leaves the scanner', (t) async {
      final app = await pumpPartner(t);
      unawaited(app.router.push<void>('/merchant/scan'));
      await pumpSheet(t);
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      await tapAndSettle(t, find.text('Done'));
      expect(topPath(app.router), '/');
    });

    testWidgets('sheets read at text scale 2.0 in dark mode', (t) async {
      final app = await pumpPartner(
        t,
        home: const MerchantScanScreen(),
        textScale: 2.0,
        themeMode: ThemeMode.dark,
      );
      app.camera.scan('studyfuel:pickup:tok');
      await pumpSheet(t);
      expect(t.takeException(), isNull);
      expect(find.text('Handed over'), findsOneWidget);
    });
  });
}

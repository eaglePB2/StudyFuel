import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/home_screen.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart' show GatedAdapter;
import '../../support/brand_finders.dart';
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/fakes.dart';

const _merchants = 'GET /v1/merchants';
const _foods = 'GET /v1/foods';

ResponseBodyFn _fail() =>
    (_) => jsonResponse(500, {'message': 'boom'});

typedef ResponseBodyFn = ResponseBody Function(RequestOptions o);

FakeAdapter _adapter([Map<String, ResponseBodyFn> over = const {}]) =>
    browseAdapter(over);

void main() {
  group('data', () {
    testWidgets('shows search bar, partners and popular foods', (t) async {
      await pumpBrowseScreen(t, const HomeScreen(), _adapter());
      await settle(t);
      expect(brandLogo(SfBrand.studyfuel), findsOneWidget);
      expect(brandLogo(SfBrand.partnerfuel), findsNothing);
      expect(find.byType(SfSearchBar), findsOneWidget);
      expect(find.text('Our partners'), findsOneWidget);
      expect(find.text('Popular foods'), findsOneWidget);
      expect(find.byType(SfMerchantCard), findsNWidgets(2));
      expect(find.byType(SfFoodCard), findsNWidgets(2));
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Closed'), findsOneWidget);
      // P4 only: no add button anywhere in P3.
      expect(find.byIcon(Icons.add), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('headings are marked as headers', (t) async {
      final handle = t.ensureSemantics();
      await pumpBrowseScreen(t, const HomeScreen(), _adapter());
      await settle(t);
      for (final h in ['Our partners', 'Popular foods']) {
        expect(
          t.getSemantics(find.text(h)),
          matchesSemantics(label: h, isHeader: true),
        );
      }
      handle.dispose();
    });

    testWidgets('search bar is one tappable node and opens /search', (t) async {
      final handle = t.ensureSemantics();
      final router = await pumpBrowseScreen(t, const HomeScreen(), _adapter());
      await settle(t);
      expectSingleNode(t, find.byType(SfSearchBar), 'Search food or stalls');
      await t.tap(find.byType(SfSearchBar));
      await t.pumpAndSettle();
      expect(topPath(router), '/search');
      handle.dispose();
    });

    testWidgets('tapping a partner and a food pushes the details routes', (
      t,
    ) async {
      final router = await pumpBrowseScreen(t, const HomeScreen(), _adapter());
      await settle(t);
      await t.tap(find.text('Kopi Corner (demo)').first);
      await t.pumpAndSettle();
      expect(topPath(router), '/merchants/3');
      router.pop();
      await t.pumpAndSettle();
      await t.tap(find.text('Nasi Lemak 41'));
      await t.pumpAndSettle();
      expect(topPath(router), '/foods/41');
    });

    testWidgets('empty sections show a short message', (t) async {
      await pumpBrowseScreen(
        t,
        const HomeScreen(),
        _adapter({
          _merchants: (_) => jsonResponse(200, {'data': <Object>[]}),
          _foods: (_) => jsonResponse(200, pageJson([])),
        }),
      );
      await settle(t);
      expect(find.text('No partners yet.'), findsOneWidget);
      expect(find.text('No food to show yet.'), findsOneWidget);
    });
  });

  testWidgets('stall and food cards get their image_url', (t) async {
    const stall = 'http://img.test/stall.jpg';
    const food = 'http://img.test/food.jpg';
    await pumpBrowseScreen(
      t,
      const HomeScreen(),
      _adapter({
        _merchants: (_) => jsonResponse(200, {
          'data': [merchantSummaryJson(imageUrl: stall)],
        }),
        _foods: (_) => jsonResponse(
          200,
          pageJson([foodSummaryJson(imageUrl: food)]),
        ),
      }),
    );
    await settle(t);
    expect(t.widget<SfMerchantCard>(find.byType(SfMerchantCard)).imageUrl, stall);
    expect(t.widget<SfFoodCard>(find.byType(SfFoodCard)).imageUrl, food);
  });

  group('loading', () {
    testWidgets('both sections show labelled skeletons', (t) async {
      final handle = t.ensureSemantics();
      final adapter = GatedAdapter(_adapter().handler)..hold();
      await pumpBrowseScreen(t, const HomeScreen(), adapter);
      await t.pump();
      expect(find.byType(SfSkeleton), findsWidgets);
      expect(find.bySemanticsLabel('Loading partners'), findsOneWidget);
      expect(find.bySemanticsLabel('Loading popular foods'), findsOneWidget);
      expect(find.byType(SfMerchantCard), findsNothing);
      adapter.release();
      await settle(t);
      expect(find.byType(SfMerchantCard), findsNWidgets(2));
      handle.dispose();
    });
  });

  group('errors', () {
    testWidgets('partners failing keeps popular foods, retry recovers', (
      t,
    ) async {
      var fail = true;
      final adapter = _adapter({
        _merchants: (o) => fail
            ? jsonResponse(500, {'message': 'boom'})
            : _adapter().handler(o),
      });
      await pumpBrowseScreen(t, const HomeScreen(), adapter);
      await settle(t);
      expect(find.byType(SfInlineBanner), findsOneWidget);
      expect(find.byType(SfFoodCard), findsNWidgets(2));
      expect(find.byType(SfMerchantCard), findsNothing);

      fail = false;
      await t.tap(find.text('Try again'));
      await settle(t);
      expect(find.byType(SfMerchantCard), findsNWidgets(2));
      expect(find.byType(SfInlineBanner), findsNothing);
    });

    testWidgets('foods failing keeps partners', (t) async {
      await pumpBrowseScreen(
        t,
        const HomeScreen(),
        _adapter({_foods: _fail()}),
      );
      await settle(t);
      expect(find.byType(SfMerchantCard), findsNWidgets(2));
      expect(find.byType(SfFoodCard), findsNothing);
      expect(find.byType(SfInlineBanner), findsOneWidget);
      expect(
        find.text(
          'Something went wrong on our side. Please try again shortly.',
        ),
        findsOneWidget,
      );
    });
  });

  group('pull to refresh', () {
    testWidgets('refreshes both sections', (t) async {
      final adapter = _adapter();
      await pumpBrowseScreen(t, const HomeScreen(), adapter);
      await settle(t);
      int count(String r) =>
          adapter.requests.where((o) => '${o.method} ${o.path}' == r).length;
      expect((count(_merchants), count(_foods)), (1, 1));

      await t.fling(find.byType(ListView).first, const Offset(0, 400), 1000);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await settle(t);
      await t.pumpAndSettle();
      expect((count(_merchants), count(_foods)), (2, 2));
      expect(find.byType(SfMerchantCard), findsNWidgets(2));
    });

    testWidgets('a failing refresh of one section leaves the other', (t) async {
      var merchantsFail = false;
      final adapter = _adapter({
        _merchants: (o) => merchantsFail
            ? jsonResponse(500, {'message': 'boom'})
            : _adapter().handler(o),
      });
      await pumpBrowseScreen(t, const HomeScreen(), adapter);
      await settle(t);
      merchantsFail = true;
      await t.fling(find.byType(ListView).first, const Offset(0, 400), 1000);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await settle(t);
      await t.pumpAndSettle();
      expect(find.byType(SfInlineBanner), findsOneWidget);
      expect(find.byType(SfFoodCard), findsNWidgets(2));
    });
  });

  group('semantics', () {
    testWidgets('cards are single labelled nodes', (t) async {
      final handle = t.ensureSemantics();
      await pumpBrowseScreen(t, const HomeScreen(), _adapter());
      await settle(t);
      expectSingleNode(
        t,
        find.byType(SfMerchantCard).first,
        'Kopi Corner (demo), open, coffee, breakfast',
      );
      expectSingleNode(
        t,
        find.byType(SfMerchantCard).last,
        'Teh Stall (demo), closed, coffee, breakfast',
      );
      expectSingleNode(
        t,
        find.byType(SfFoodCard).first,
        'Nasi Lemak 41, RM 8.50, Kopi Corner (demo), rating 4.5 of 5',
      );
      expectSingleNode(
        t,
        find.byType(SfFoodCard).last,
        'Nasi Lemak 42, RM 8.50, Kopi Corner (demo)',
      );
      handle.dispose();
    });

    testWidgets('error banner is a live region', (t) async {
      final handle = t.ensureSemantics();
      await pumpBrowseScreen(
        t,
        const HomeScreen(),
        _adapter({_foods: _fail()}),
      );
      await settle(t);
      expect(
        t.getSemantics(find.byType(SfInlineBanner)),
        matchesSemantics(isLiveRegion: true, hasEnabledState: false),
      );
      handle.dispose();
    });
  });

  group('stress: text scale and landscape', () {
    for (final (name, size, scale) in [
      ('2.0x', portrait, 2.0),
      ('landscape', landscape, 1.0),
      ('2.0x + landscape', landscape, 2.0),
    ]) {
      testWidgets('no overflow and food reachable at $name', (t) async {
        await pumpBrowseScreen(
          t,
          const HomeScreen(),
          _adapter(),
          size: size,
          textScale: scale,
        );
        await settle(t);
        expect(t.takeException(), isNull);
        // The last popular food is reachable by scrolling.
        final last = find.text('Nasi Lemak 42');
        await scrollTo(t, last);
        expect(last, findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('partner row grows with text at $name', (t) async {
        await pumpBrowseScreen(
          t,
          const HomeScreen(),
          _adapter(),
          size: size,
          textScale: scale,
        );
        await settle(t);
        final card = t.getSize(find.byType(SfMerchantCard).first);
        expect(card.height, greaterThanOrEqualTo(48));
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('partner card is taller at 2.0x than at 1.0x', (t) async {
      await pumpBrowseScreen(t, const HomeScreen(), _adapter());
      await settle(t);
      final normal = t.getSize(find.byType(SfMerchantCard).first).height;
      await pumpBrowseScreen(t, const HomeScreen(), _adapter(), textScale: 2.0);
      await settle(t);
      final big = t.getSize(find.byType(SfMerchantCard).first).height;
      expect(big, greaterThan(normal));
    });

    testWidgets('loading skeleton does not overflow at 2.0x landscape', (
      t,
    ) async {
      final adapter = GatedAdapter(_adapter().handler)..hold();
      await pumpBrowseScreen(
        t,
        const HomeScreen(),
        adapter,
        size: landscape,
        textScale: 2.0,
      );
      await t.pump();
      expect(t.takeException(), isNull);
      adapter.release();
      await settle(t);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ListView;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/food_details_screen.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/orders/food_reviews_screen.dart';
import 'package:studyfuel/features/orders/review_tile.dart';

import '../../support/browse_harness.dart';
import '../../support/orders_harness.dart';

const _food = FoodDetailsScreen(id: 41);

/// Reviews are dated 2026-12-01 09:30 +08:00; "now" is two days later.
final _now = DateTime.parse('2026-12-03T09:30:00+08:00');
final _clock = clockProvider.overrideWithValue(() => _now);

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await settle(t);
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  group('section on the food page', () {
    testWidgets('shows the first 3 reviews with relative dates', (t) async {
      final repo = FakeOrdersRepo()
        ..onReviews = ((id, p) async => reviewPage([1, 2, 3, 4, 5]));
      await pumpOrders(t, _food, repo, overrides: [_clock], size: tall);
      expect(find.text('Reviews'), findsOneWidget);
      expect(find.byType(ReviewTile), findsNWidgets(3));
      expect(find.text('Crispy and hot'), findsNWidgets(3));
      expect(find.text('Aina R. · 2 days ago'), findsNWidgets(3));
      expect(find.text('See all reviews'), findsOneWidget);
    });

    testWidgets('3 or fewer on one page: no See all', (t) async {
      final repo = FakeOrdersRepo()
        ..onReviews = ((id, p) async => reviewPage([1, 2]));
      await pumpOrders(t, _food, repo, size: tall);
      expect(find.byType(ReviewTile), findsNWidgets(2));
      expect(find.text('See all reviews'), findsNothing);
    });

    testWidgets('none: No reviews yet', (t) async {
      await pumpOrders(t, _food, FakeOrdersRepo(), size: tall);
      expect(find.text('No reviews yet'), findsOneWidget);
      expect(find.byType(ReviewTile), findsNothing);
      expect(find.text('See all reviews'), findsNothing);
    });

    testWidgets('a failing section keeps the food page; Try again recovers', (
      t,
    ) async {
      var fail = true;
      final repo = FakeOrdersRepo()
        ..onReviews = ((id, p) async {
          if (fail) throw const ApiNetworkException();
          return reviewPage([1]);
        });
      await pumpOrders(t, _food, repo, size: tall);
      expect(find.text('Nasi Lemak 41'), findsOneWidget);
      expect(find.text('Add to cart · RM 8.50'), findsOneWidget);
      expect(find.byType(SfInlineBanner), findsOneWidget);

      fail = false;
      await _tap(t, find.text('Try again'));
      expect(find.byType(ReviewTile), findsOneWidget);
      expect(find.byType(SfInlineBanner), findsNothing);
    });

    testWidgets('See all reviews opens the reviews page', (t) async {
      final repo = FakeOrdersRepo()
        ..onReviews = ((id, p) async => reviewPage([1, 2, 3, 4]));
      final router = await pumpOrders(
        t,
        _food,
        repo,
        size: tall,
      );
      await _tap(t, find.text('See all reviews'));
      expect(topPath(router), '/foods/41/reviews');
      expect(find.byType(FoodReviewsScreen), findsOneWidget);
      expect(find.byType(ReviewTile), findsNWidgets(4));
    });
  });

  group('all reviews page', () {
    const page = FoodReviewsScreen(id: 41);

    testWidgets('paginates near the end', (t) async {
      final calls = <int>[];
      final repo = FakeOrdersRepo()
        ..onReviews = ((id, p) async {
          calls.add(p);
          return p == 1
              ? reviewPage([for (var i = 1; i <= 10; i++) i], last: 2)
              : reviewPage([11], current: 2, last: 2);
        });
      await pumpOrders(t, page, repo);
      expect(calls, [1]);
      await t.fling(find.byType(ListView), const Offset(0, -3000), 3000);
      await settle(t);
      expect(calls, [1, 2]);
      await t.fling(find.byType(ListView), const Offset(0, -3000), 3000);
      await settle(t);
      expect(calls, [1, 2], reason: 'no page 3');
    });

    testWidgets('empty state', (t) async {
      await pumpOrders(t, page, FakeOrdersRepo());
      expect(find.text('No reviews yet'), findsOneWidget);
    });

    testWidgets('error state', (t) async {
      final failing = FakeOrdersRepo()
        ..onReviews = ((id, p) async => throw const ApiServerException(500));
      await pumpOrders(t, page, failing);
      expect(find.byType(SfErrorState), findsOneWidget);
    });

    testWidgets('a bad id is not available', (t) async {
      await pumpOrders(t, const FoodReviewsScreen(id: null), FakeOrdersRepo());
      expect(find.text('This food is no longer available'), findsOneWidget);
    });
  });
}

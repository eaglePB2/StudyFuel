import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_sales/partner_reviews_screen.dart';
import 'package:studyfuel/features/merchant_sales/providers/sales_providers.dart';

import '../../support/browse_harness.dart';
import '../../support/partner_sales_harness.dart';

/// [perPage] reviews on each of [last] pages, ids unique across pages.
FakeSalesRepo _paged({int last = 3, int perPage = 20}) =>
    FakeSalesRepo()
      ..onReviews = (page) async => reviewPage(
        [
          for (var i = 0; i < perPage; i++)
            PartnerReview.fromJson(
              reviewJson(id: page * 100 + i, comment: 'Comment p$page #$i'),
            ),
        ],
        current: page,
        last: last,
      );

Future<ProviderContainer> _pump(WidgetTester t, FakeSalesRepo repo) =>
    pumpSales(t, repo, home: const PartnerReviewsScreen());

/// Jumps to the bottom (a fling would run on into the next page).
void _jumpToEnd(WidgetTester t) {
  final position = t
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  position.jumpTo(position.maxScrollExtent);
}

Future<void> _scrollToEnd(WidgetTester t) async {
  _jumpToEnd(t);
  await settle(t);
}

void main() {
  testWidgets('loads page 1, then the next page near the end', (t) async {
    final repo = _paged();
    final c = await _pump(t, repo);
    expect(find.text('Reviews'), findsOneWidget);
    expect(find.text('Comment p1 #0'), findsOneWidget);
    expect(repo.reviewCalls, [1]);
    await _scrollToEnd(t);
    expect(repo.reviewCalls, [1, 2]);
    expect(c.read(partnerReviewsProvider).items, hasLength(40));
  });

  testWidgets('stops at the last page', (t) async {
    final repo = _paged();
    await _pump(t, repo);
    for (var i = 0; i < 5; i++) {
      await _scrollToEnd(t);
    }
    expect(repo.reviewCalls, [1, 2, 3]);
    expect(find.text('Comment p3 #19'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a loading indicator while the next page loads', (t) async {
    final gate = Completer<void>();
    final repo = _paged();
    final first = repo.onReviews;
    repo.onReviews = (page) async {
      if (page == 2) await gate.future;
      return first(page);
    };
    await _pump(t, repo);
    _jumpToEnd(t);
    await t.pump();
    await t.pump();
    _jumpToEnd(t); // the indicator is one more row
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.complete();
    await settle(t);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failed page keeps the loaded reviews and retries', (t) async {
    final repo = _paged();
    final ok = repo.onReviews;
    repo.onReviews = (page) async =>
        page == 2 ? throw const ApiNetworkException() : ok(page);
    await _pump(t, repo);
    await _scrollToEnd(t);
    _jumpToEnd(t); // the failure footer is one more row
    await t.pump();
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Comment p1 #19'), findsOneWidget);

    repo.onReviews = ok;
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(repo.reviewCalls, [1, 2, 2]);
    expect(find.textContaining('Could not reach the server'), findsNothing);
    expect(find.text('Comment p2 #0'), findsOneWidget);
  });

  testWidgets('a failed first page shows an error with retry', (t) async {
    final repo = FakeSalesRepo()
      ..onReviews = (_) async => throw const ApiServerException(500);
    await _pump(t, repo);
    expect(find.byType(SfErrorState), findsOneWidget);
    repo.onReviews = (page) async => reviewPage([review()]);
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.byType(SfErrorState), findsNothing);
    expect(find.text('Sambal was great'), findsOneWidget);
  });

  testWidgets('no reviews: a calm empty state', (t) async {
    final repo = FakeSalesRepo()..onReviews = (_) async => reviewPage([]);
    await _pump(t, repo);
    expect(find.text('No reviews yet'), findsOneWidget);
  });

  testWidgets('pull to refresh reloads page 1', (t) async {
    final repo = _paged();
    await _pump(t, repo);
    await t.fling(find.byType(ListView).first, const Offset(0, 400), 1000);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(repo.reviewCalls, [1, 1]);
  });

  testWidgets('fits 360x800 at 1.3x text', (t) async {
    await pumpSales(
      t,
      _paged(),
      home: const PartnerReviewsScreen(),
      textScale: 1.3,
    );
    expect(t.takeException(), isNull);
    expect(find.byType(SfReviewTile), findsWidgets);
  });

  testWidgets('a hidden review shows the badge, reason and dimmed text', (
    t,
  ) async {
    final repo = FakeSalesRepo()
      ..onReviews = (page) async => reviewPage(
        [
          PartnerReview.fromJson(reviewJson(id: 1, comment: 'Visible one')),
          PartnerReview.fromJson(
            reviewJson(id: 2, comment: 'Rude one', hiddenReason: 'Abuse'),
          ),
        ],
        current: 1,
        last: 1,
      );
    await _pump(t, repo);
    expect(find.text('Hidden by admin'), findsOneWidget);
    expect(find.text('Abuse'), findsOneWidget);
    Color? colorOf(String s) =>
        t.widget<Text>(find.text(s)).style?.color;
    expect(colorOf('Rude one'), isNot(colorOf('Visible one')));
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_sales_repository.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/providers/csv_sharer.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// The selected range. Lives as long as the app session, not saved to disk.
final salesRangeProvider = NotifierProvider<SalesRangeNotifier, SalesRange>(
  SalesRangeNotifier.new,
);

class SalesRangeNotifier extends Notifier<SalesRange> {
  @override
  SalesRange build() => SalesRange.today;

  void select(SalesRange range) => state = range;
}

/// One range's dashboard. Dropped when the range is not on screen, so coming
/// back to a range fetches afresh. The tab itself stays mounted, so the shell
/// invalidates this when Sales is selected; a refetch keeps the old value.
/// No polling.
final salesDashboardProvider = FutureProvider.autoDispose
    .family<SalesDashboard, SalesRange>(
      (ref, range) =>
          ref.watch(partnerSalesRepositoryProvider).dashboard(range),
      // Show the error at once (the screen has a retry); no hidden backoff.
      retry: (_, _) => null,
    );

/// The stall's reviews, newest first.
final partnerReviewsProvider =
    NotifierProvider.autoDispose<
      PartnerReviewsNotifier,
      PagedState<PartnerReview>
    >(PartnerReviewsNotifier.new);

class PartnerReviewsNotifier extends PagedNotifier<PartnerReview> {
  @override
  Future<PagedResult<PartnerReview>> fetch(int page) =>
      ref.read(partnerSalesRepositoryProvider).reviews(page: page);
}

/// True while a CSV export runs, so the action can disable itself.
final salesExportProvider =
    NotifierProvider.autoDispose<SalesExportNotifier, bool>(
      SalesExportNotifier.new,
    );

class SalesExportNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// Downloads [range] and opens the share sheet. Throws [ApiException]; a
  /// second call while one runs does nothing.
  Future<void> run(SalesRange range) async {
    if (state) return;
    state = true;
    try {
      final file = await ref
          .read(partnerSalesRepositoryProvider)
          .exportCsv(range);
      await ref.read(csvSharerProvider).share(file);
    } on Object catch (e) {
      throw ApiException.of(e);
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

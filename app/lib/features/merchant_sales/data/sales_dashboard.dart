import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';

/// A stat for the current and the previous window. [previous] is null only
/// for the average, when the previous window had no orders.
class SalesStat {
  const SalesStat(this.current, this.previous);

  factory SalesStat.fromJson(Object? json) {
    final m = asMap(json, 'stat');
    return SalesStat(
      m.opt<num>('current')?.toInt(),
      m.opt<num>('previous')?.toInt(),
    );
  }

  final int? current;
  final int? previous;

  /// For stats that are never null (revenue, orders, items).
  int get now => current ?? 0;
  int get before => previous ?? 0;
}

class SalesPoint {
  const SalesPoint({
    required this.start,
    required this.orders,
    required this.revenueSen,
  });

  factory SalesPoint.fromJson(Object? json) {
    final m = asMap(json, 'point');
    return SalesPoint(
      start: wallClock(m.req<String>('start')),
      orders: m.req<num>('orders').toInt(),
      revenueSen: m.req<num>('revenue_sen').toInt(),
    );
  }

  /// The point's time as the server wrote it, in the shop's zone.
  final DateTime start;
  final int orders;
  final int revenueSen;
}

/// `2026-11-27T00:00:00+08:00` -> 2026-11-27 00:00 with the date and time
/// fields exactly as written. `DateTime.parse` would convert to UTC and shift
/// the hour and even the day. Throws [FormatException] on a bad value.
DateTime wallClock(String iso) {
  final m = RegExp(r'^(\d{4})-(\d\d)-(\d\d)[T ](\d\d):(\d\d)').firstMatch(iso);
  if (m == null) throw FormatException('"$iso" is not a timestamp');
  final n = [for (var i = 1; i <= 5; i++) int.parse(m.group(i)!)];
  return DateTime(n[0], n[1], n[2], n[3], n[4]);
}

class TopFood {
  const TopFood({
    required this.name,
    required this.quantity,
    required this.revenueSen,
    required this.isDeleted,
  });

  factory TopFood.fromJson(Object? json) {
    final m = asMap(json, 'food');
    return TopFood(
      name: m.req<String>('name'),
      quantity: m.req<num>('quantity').toInt(),
      revenueSen: m.req<num>('revenue_sen').toInt(),
      isDeleted: m.opt<bool>('is_deleted') ?? false,
    );
  }

  final String name;
  final int quantity;
  final int revenueSen;
  final bool isDeleted;
}

class RatingWindow {
  const RatingWindow({
    required this.average,
    required this.count,
    required this.previousAverage,
    required this.previousCount,
  });

  factory RatingWindow.fromJson(Object? json) {
    final m = asMap(json, 'rating');
    return RatingWindow(
      average: m.opt<num>('average')?.toDouble(),
      count: m.req<num>('count').toInt(),
      previousAverage: m.opt<num>('previous_average')?.toDouble(),
      previousCount: m.req<num>('previous_count').toInt(),
    );
  }

  final double? average;
  final int count;
  final double? previousAverage;
  final int previousCount;
}

class AllTimeRating {
  const AllTimeRating({required this.average, required this.count});

  factory AllTimeRating.fromJson(Object? json) {
    final m = asMap(json, 'rating');
    return AllTimeRating(
      average: m.opt<num>('average')?.toDouble(),
      count: m.req<num>('count').toInt(),
    );
  }

  final double? average;
  final int count;
}

/// `GET /partner/dashboard`. The window timestamps are not read: the app
/// shows the range, not its bounds.
class SalesDashboard {
  const SalesDashboard({
    required this.revenue,
    required this.orders,
    required this.itemsSold,
    required this.averageOrder,
    required this.points,
    required this.byHour,
    required this.topFoods,
    required this.rating,
    required this.allTime,
    required this.recentReviews,
  });

  factory SalesDashboard.fromJson(Object? json) {
    final m = asMap(json, 'dashboard');
    final stats = m.obj('stats');
    final byHour = m.list('by_hour', (e) => (e! as num).toInt());
    if (byHour.length != 24) throw const FormatException('by_hour needs 24');
    final rating = m.obj('rating');
    return SalesDashboard(
      revenue: SalesStat.fromJson(stats['revenue_sen']),
      orders: SalesStat.fromJson(stats['orders']),
      itemsSold: SalesStat.fromJson(stats['items_sold']),
      averageOrder: SalesStat.fromJson(stats['average_order_sen']),
      points: m.obj('series').list('points', SalesPoint.fromJson),
      byHour: byHour,
      topFoods: m.list('top_foods', TopFood.fromJson),
      rating: RatingWindow.fromJson(rating['range']),
      allTime: AllTimeRating.fromJson(rating['all_time']),
      recentReviews: m.list('recent_reviews', PartnerReview.fromJson),
    );
  }

  final SalesStat revenue;
  final SalesStat orders;
  final SalesStat itemsSold;
  final SalesStat averageOrder;

  /// 24 hourly points for Today, 7 or 30 daily points otherwise.
  final List<SalesPoint> points;

  /// Order counts by hour of day, 24 values.
  final List<int> byHour;
  final List<TopFood> topFoods;
  final RatingWindow rating;
  final AllTimeRating allTime;
  final List<PartnerReview> recentReviews;

  bool get hasSales => orders.now > 0;
}

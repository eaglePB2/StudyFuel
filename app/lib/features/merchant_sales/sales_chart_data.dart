import 'package:studyfuel/core/components/sf_bar_chart.dart';
import 'package:studyfuel/core/components/sf_price.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _hh(int h) => h.toString().padLeft(2, '0');

/// `12:00–13:00` (the last hour ends at `00:00`).
String hourRange(int hour) => '${_hh(hour)}:00–${_hh((hour + 1) % 24)}:00';

/// `Wed 2 Dec`.
String dayLabel(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

String ordersLabel(int n) => '$n ${n == 1 ? 'order' : 'orders'}';

/// The hour with the most orders (earliest on a tie); null when all are 0.
int? busiestHour(List<int> byHour) {
  var best = -1;
  for (var h = 0; h < byHour.length; h++) {
    if (byHour[h] > 0 && (best < 0 || byHour[h] > byHour[best])) best = h;
  }
  return best < 0 ? null : best;
}

/// Bars, axis labels, tooltips and the screen-reader summary of the revenue
/// chart. Hours and days are read from the point's own fields (see
/// [wallClock]), never converted.
({List<SfBar> bars, String summary}) salesChart(
  List<SalesPoint> points,
  SalesRange range,
) {
  String name(SalesPoint p) =>
      range.isHourly ? hourRange(p.start.hour) : dayLabel(p.start);
  String? label(int i, SalesPoint p) => switch (range) {
    SalesRange.today => i % 3 == 0 ? _hh(p.start.hour) : null,
    SalesRange.week => _weekdays[p.start.weekday - 1],
    SalesRange.month => i % 5 == 0 ? '${p.start.day}' : null,
  };

  final bars = [
    for (var i = 0; i < points.length; i++)
      SfBar(
        value: points[i].revenueSen.toDouble(),
        label: label(i, points[i]),
        tooltip:
            '${name(points[i])}\n${SfPrice.format(points[i].revenueSen, grouped: true)}'
            ' · ${ordersLabel(points[i].orders)}',
      ),
  ];

  final total = points.fold<int>(0, (s, p) => s + p.revenueSen);
  final orders = points.fold<int>(0, (s, p) => s + p.orders);
  SalesPoint? best;
  for (final p in points) {
    if (p.revenueSen > 0 && (best == null || p.revenueSen > best.revenueSen)) {
      best = p;
    }
  }
  final summary = StringBuffer(
    'Revenue ${SfPrice.format(total, grouped: true)} from ${ordersLabel(orders)}.',
  );
  if (best != null) {
    summary.write(
      ' Best ${range.isHourly ? 'hour' : 'day'} ${name(best)}, '
      '${SfPrice.format(best.revenueSen, grouped: true)}.',
    );
  }
  return (bars: bars, summary: summary.toString());
}

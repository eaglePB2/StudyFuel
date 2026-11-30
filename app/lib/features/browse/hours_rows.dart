import 'package:studyfuel/core/components/sf_hours_row.dart';
import 'package:studyfuel/features/browse/data/merchant_hours.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _hm(String t) => t.length > 5 ? t.substring(0, 5) : t;

/// Table rows for the open days the server lists (weekday 1 = Mon). Only
/// formats; it never decides whether the shop is open or which day is today.
List<SfHoursRow> hoursRowsFor(List<MerchantHours> hours) => [
  for (final h in hours)
    if (h.weekday >= 1 && h.weekday <= 7)
      SfHoursRow(
        day: _days[h.weekday - 1],
        hours: '${_hm(h.opensAt)}–${_hm(h.closesAt)}',
        breakHours: h.breakStartsAt != null && h.breakEndsAt != null
            ? 'Break ${_hm(h.breakStartsAt!)}–${_hm(h.breakEndsAt!)}'
            : null,
      ),
];

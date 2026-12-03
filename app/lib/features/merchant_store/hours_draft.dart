import 'package:studyfuel/features/browse/data/merchant_hours.dart';

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Minutes after midnight as `HH:MM`, 24 hour.
String hm(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// `HH:MM` (a trailing `:SS` is ignored) as minutes after midnight.
int parseHm(String t) =>
    int.parse(t.substring(0, 2)) * 60 + int.parse(t.substring(3, 5));

/// Error lines of one day: [hours] sits under Opens / Closes, [breakRange]
/// under the break times.
typedef DayErrors = ({String? hours, String? breakRange});

/// The server's day rules (docs/api/partner-store-v1.md), in minutes:
/// opens < closes; a break has both times or neither; with a break,
/// opens < start < end < closes.
DayErrors validateDay({
  required int opens,
  required int closes,
  int? breakStarts,
  int? breakEnds,
}) {
  if (opens >= closes) {
    return (hours: 'Opens must be before closes.', breakRange: null);
  }
  if ((breakStarts == null) != (breakEnds == null)) {
    return (
      hours: null,
      breakRange: 'Set both break times, or turn the break off.',
    );
  }
  if (breakStarts == null || breakEnds == null) {
    return (hours: null, breakRange: null);
  }
  if (breakStarts >= breakEnds) {
    return (hours: null, breakRange: 'Break must start before it ends.');
  }
  if (breakStarts <= opens || breakEnds >= closes) {
    return (
      hours: null,
      breakRange: 'Break must fall between opening and closing time.',
    );
  }
  return (hours: null, breakRange: null);
}

/// One weekday in the editor. A closed day keeps no times.
class DayDraft {
  const DayDraft({
    this.open = false,
    this.opens = 8 * 60,
    this.closes = 17 * 60,
    this.hasBreak = false,
    this.breakStarts = 13 * 60,
    this.breakEnds = 14 * 60,
  });

  factory DayDraft.fromHours(MerchantHours? h) {
    if (h == null) return const DayDraft();
    final start = h.breakStartsAt;
    final end = h.breakEndsAt;
    return DayDraft(
      open: true,
      opens: parseHm(h.opensAt),
      closes: parseHm(h.closesAt),
      hasBreak: start != null && end != null,
      breakStarts: start == null ? 13 * 60 : parseHm(start),
      breakEnds: end == null ? 14 * 60 : parseHm(end),
    );
  }

  final bool open;
  final int opens;
  final int closes;
  final bool hasBreak;
  final int breakStarts;
  final int breakEnds;

  DayDraft copyWith({
    bool? open,
    int? opens,
    int? closes,
    bool? hasBreak,
    int? breakStarts,
    int? breakEnds,
  }) => DayDraft(
    open: open ?? this.open,
    opens: opens ?? this.opens,
    closes: closes ?? this.closes,
    hasBreak: hasBreak ?? this.hasBreak,
    breakStarts: breakStarts ?? this.breakStarts,
    breakEnds: breakEnds ?? this.breakEnds,
  );

  /// Nothing to check for a closed day.
  DayErrors get errors => open
      ? validateDay(
          opens: opens,
          closes: closes,
          breakStarts: hasBreak ? breakStarts : null,
          breakEnds: hasBreak ? breakEnds : null,
        )
      : (hours: null, breakRange: null);

  /// Body of one `hours` entry; break fields are null without a break.
  Map<String, dynamic> toJson(int weekday) => {
    'weekday': weekday,
    'opens_at': hm(opens),
    'closes_at': hm(closes),
    'break_starts_at': hasBreak ? hm(breakStarts) : null,
    'break_ends_at': hasBreak ? hm(breakEnds) : null,
  };

  /// What differs matters for "dirty": a closed day ignores its old times.
  String get sig => open
      ? '$opens|$closes|${hasBreak ? '$breakStarts|$breakEnds' : '-'}'
      : 'closed';
}

/// Monday to Sunday from the open days the server lists.
List<DayDraft> draftsFrom(List<MerchantHours> hours) => [
  for (var d = 1; d <= 7; d++)
    DayDraft.fromHours(hours.where((h) => h.weekday == d).firstOrNull),
];

const _shortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Mon–Fri 08:00–17:00 · Sat–Sun closed": runs of days with the same hours.
String hoursSummary(List<MerchantHours> hours) {
  final drafts = draftsFrom(hours);
  String text(DayDraft d) =>
      d.open ? '${hm(d.opens)}–${hm(d.closes)}' : 'closed';
  final parts = <String>[];
  for (var i = 0; i < 7;) {
    var j = i;
    while (j + 1 < 7 && drafts[j + 1].sig == drafts[i].sig) {
      j++;
    }
    final days = i == j ? _shortDays[i] : '${_shortDays[i]}–${_shortDays[j]}';
    parts.add('$days ${text(drafts[i])}');
    i = j + 1;
  }
  return parts.length == 1 && !drafts.first.open
      ? 'Closed every day'
      : parts.join(' · ');
}

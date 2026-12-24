import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/config/app_config.dart';

/// Wall-clock time in the device's zone, e.g. `09:31` or `9:31 AM`.
String clockLabel(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// A pickup slot as the stall owners read it: 24h, no AM/PM, e.g. `12:30`.
/// Always campus wall-clock time ([kCampusUtcOffset]), not the device zone.
String slotTime(DateTime time) {
  final t = time.toUtc().add(kCampusUtcOffset);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}';
}

/// Medium date in the device's zone, e.g. `Dec 9, 2026`.
String dateLabel(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatMediumDate(time.toLocal());

/// "Just now", "5 minutes ago", "2 days ago", "3 months ago".
String relativeDate(DateTime when, DateTime now) {
  final d = now.difference(when);
  String ago(int n, String unit) => '$n $unit${n == 1 ? '' : 's'} ago';
  if (d.inMinutes < 1) return 'Just now';
  if (d.inHours < 1) return ago(d.inMinutes, 'minute');
  if (d.inDays < 1) return ago(d.inHours, 'hour');
  if (d.inDays < 30) return ago(d.inDays, 'day');
  if (d.inDays < 365) return ago(d.inDays ~/ 30, 'month');
  return ago(d.inDays ~/ 365, 'year');
}

/// "SF-7K3Q9P" -> "S F, 7, K, 3, Q, 9, P" so a screen reader spells the code.
String spokenCode(String code) {
  final parts = code.split('-');
  String spell(String s, String sep) => s.split('').join(sep);
  return [
    spell(parts.first, ' '),
    ...parts.skip(1).map((p) => spell(p, ', ')),
  ].join(', ');
}

import 'package:studyfuel/features/browse/data/json_read.dart';

/// One open day. Times are 'HH:mm' strings in the server's timezone.
class MerchantHours {
  const MerchantHours({
    required this.weekday,
    required this.opensAt,
    required this.closesAt,
    this.breakStartsAt,
    this.breakEndsAt,
  });

  factory MerchantHours.fromJson(Object? json) {
    final m = asMap(json, 'hours');
    return MerchantHours(
      weekday: m.req<num>('weekday').toInt(),
      opensAt: m.req<String>('opens_at'),
      closesAt: m.req<String>('closes_at'),
      breakStartsAt: m.opt<String>('break_starts_at'),
      breakEndsAt: m.opt<String>('break_ends_at'),
    );
  }

  /// 1 = Monday ... 7 = Sunday.
  final int weekday;
  final String opensAt;
  final String closesAt;
  final String? breakStartsAt;
  final String? breakEndsAt;
}

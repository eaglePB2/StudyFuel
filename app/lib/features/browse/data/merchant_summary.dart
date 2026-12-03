import 'package:studyfuel/features/browse/data/json_read.dart';

class MerchantSummary {
  const MerchantSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.tags,
    required this.isOpenNow,
    this.isPaused = false,
    this.pausedUntil,
  });

  factory MerchantSummary.fromJson(Object? json) =>
      MerchantSummary.fromMap(asMap(json, 'merchant'));

  factory MerchantSummary.fromMap(Map<String, dynamic> m) => MerchantSummary(
    id: m.req<num>('id').toInt(),
    name: m.req<String>('name'),
    imageUrl: m.opt<String>('image_url'),
    tags: m.list<String>('tags', (e) => e! as String),
    isOpenNow: m.req<bool>('is_open_now'),
    isPaused: m.opt<bool>('is_paused') ?? false,
    pausedUntil: m.optTime('paused_until'),
  );

  final int id;
  final String name;
  final String? imageUrl;
  final List<String> tags;
  final bool isOpenNow;

  /// Taking no new orders (`is_open_now` is already false then).
  final bool isPaused;

  /// When a timed pause ends; null while paused until reopened.
  final DateTime? pausedUntil;
}

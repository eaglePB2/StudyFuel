import 'package:flutter/foundation.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';

/// `GET /me/stats` (students only).
@immutable
class ProfileStats {
  const ProfileStats({required this.ordersCollected, required this.memberSince});

  factory ProfileStats.fromJson(Map<String, dynamic> json) => ProfileStats(
    ordersCollected: json.req<int>('orders_collected'),
    memberSince: DateTime.parse(json.req<String>('member_since')),
  );

  final int ordersCollected;
  final DateTime memberSince;

  @override
  bool operator ==(Object other) =>
      other is ProfileStats &&
      other.ordersCollected == ordersCollected &&
      other.memberSince == memberSince;

  @override
  int get hashCode => Object.hash(ordersCollected, memberSince);
}

import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/shared/admin_hidden.dart';

/// One visible rating of the stall's food (PartnerReview in
/// docs/api/partner-dashboard-v1.md).
class PartnerReview {
  const PartnerReview({
    required this.id,
    required this.stars,
    required this.comment,
    required this.reviewer,
    required this.foodName,
    required this.updatedAt,
    this.hidden,
  });

  factory PartnerReview.fromJson(Object? json) {
    final m = asMap(json, 'review');
    return PartnerReview(
      id: m.req<num>('id').toInt(),
      stars: m.req<num>('stars').toInt(),
      comment: blankToNull(m.opt<String>('comment')),
      reviewer: m.req<String>('reviewer'),
      foodName: m.req<String>('food_name'),
      updatedAt: DateTime.parse(m.req<String>('updated_at')),
      hidden: AdminHidden.tryParse(m['hidden']),
    );
  }

  final int id;
  final int stars;
  final String? comment;
  final String reviewer;
  final String foodName;
  final DateTime updatedAt;

  /// Set when an admin hid the review; null = visible.
  final AdminHidden? hidden;
}

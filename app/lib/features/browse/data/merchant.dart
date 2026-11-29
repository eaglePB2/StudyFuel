import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/merchant_hours.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';

class Merchant {
  const Merchant({
    required this.summary,
    required this.hours,
    this.description,
    this.address,
    this.phone,
    this.email,
  });

  factory Merchant.fromJson(Object? json) {
    final m = asMap(json, 'merchant');
    return Merchant(
      summary: MerchantSummary.fromMap(m),
      description: blankToNull(m.opt<String>('description')),
      address: blankToNull(m.opt<String>('address')),
      phone: blankToNull(m.opt<String>('phone')),
      email: blankToNull(m.opt<String>('email')),
      hours: m.list('hours', MerchantHours.fromJson),
    );
  }

  final MerchantSummary summary;
  final String? description;
  final String? address;
  final String? phone;
  final String? email;

  /// Open days only, ordered by weekday.
  final List<MerchantHours> hours;

  int get id => summary.id;
  String get name => summary.name;
  String? get imageUrl => summary.imageUrl;
  List<String> get tags => summary.tags;
  bool get isOpenNow => summary.isOpenNow;
}

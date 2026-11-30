import 'package:studyfuel/features/browse/data/json_read.dart';

class FoodMerchantRef {
  const FoodMerchantRef({required this.id, required this.name});

  factory FoodMerchantRef.fromJson(Object? json) {
    final m = asMap(json, 'merchant');
    return FoodMerchantRef(
      id: m.req<num>('id').toInt(),
      name: m.req<String>('name'),
    );
  }

  final int id;
  final String name;
}

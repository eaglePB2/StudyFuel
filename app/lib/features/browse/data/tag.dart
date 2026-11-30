import 'package:studyfuel/features/browse/data/json_read.dart';

class Tag {
  const Tag({required this.slug, required this.name, required this.foodCount});

  factory Tag.fromJson(Object? json) {
    final m = asMap(json, 'tag');
    return Tag(
      slug: m.req<String>('slug'),
      name: m.req<String>('name'),
      foodCount: m.req<num>('food_count').toInt(),
    );
  }

  final String slug;
  final String name;
  final int foodCount;
}

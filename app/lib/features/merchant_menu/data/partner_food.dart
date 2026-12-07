import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/shared/admin_hidden.dart';

/// Filter chips of the Menu tab; [param] is the API's `filter` value.
enum MenuFilter {
  all('all', 'All'),
  on('on', 'On menu'),
  off('off', 'Off menu'),
  lowStock('low_stock', 'Low stock');

  const MenuFilter(this.param, this.label);

  final String param;
  final String label;
}

/// One food of the stall (docs/api/partner-menu-v1.md "PartnerFood").
class PartnerFood {
  const PartnerFood({
    required this.id,
    required this.name,
    required this.description,
    required this.priceSen,
    required this.stock,
    required this.isActive,
    required this.lowStock,
    required this.imageUrl,
    required this.tags,
    required this.ratingAverage,
    required this.ratingCount,
    required this.updatedAt,
    this.adminHidden,
  });

  factory PartnerFood.fromJson(Object? json) {
    final m = asMap(json, 'food');
    return PartnerFood(
      id: m.req<int>('id'),
      name: m.req<String>('name'),
      description: m.opt<String>('description'),
      priceSen: m.req<int>('price_sen'),
      stock: m.req<int>('stock'),
      isActive: m.req<bool>('is_active'),
      lowStock: m.req<bool>('low_stock'),
      imageUrl: m.opt<String>('image_url'),
      tags: m.list<String>('tags', (e) => e! as String),
      ratingAverage: m.opt<num>('rating_average')?.toDouble(),
      ratingCount: m.opt<int>('rating_count') ?? 0,
      updatedAt: m.optTime('updated_at'),
      adminHidden: AdminHidden.tryParse(m['admin_hidden']),
    );
  }

  final int id;
  final String name;
  final String? description;
  final int priceSen;
  final int stock;
  final bool isActive;
  final bool lowStock;
  final String? imageUrl;
  final List<String> tags;
  final double? ratingAverage;
  final int ratingCount;
  final DateTime? updatedAt;

  /// Set when an admin hid the food; null = not hidden.
  final AdminHidden? adminHidden;

  /// What the server counts under "On menu": admin-hidden foods are Off.
  bool get countsAsOn => isActive && adminHidden == null;

  PartnerFood copyWith({int? stock, bool? isActive, bool? lowStock}) =>
      PartnerFood(
        id: id,
        name: name,
        description: description,
        priceSen: priceSen,
        stock: stock ?? this.stock,
        isActive: isActive ?? this.isActive,
        lowStock: lowStock ?? this.lowStock,
        imageUrl: imageUrl,
        tags: tags,
        ratingAverage: ratingAverage,
        ratingCount: ratingCount,
        updatedAt: updatedAt,
        adminHidden: adminHidden,
      );
}

/// `meta.counts`: totals the chips show, regardless of filter and search.
class MenuCounts {
  const MenuCounts({
    this.all = 0,
    this.on = 0,
    this.off = 0,
    this.lowStock = 0,
  });

  factory MenuCounts.fromJson(Object? json) {
    final m = asMap(json, 'counts');
    return MenuCounts(
      all: m.req<int>('all'),
      on: m.req<int>('on'),
      off: m.req<int>('off'),
      lowStock: m.req<int>('low_stock'),
    );
  }

  final int all;
  final int on;
  final int off;
  final int lowStock;

  int of(MenuFilter f) => switch (f) {
    MenuFilter.all => all,
    MenuFilter.on => on,
    MenuFilter.off => off,
    MenuFilter.lowStock => lowStock,
  };

  /// Moves one food between On and Off (an optimistic switch flip).
  MenuCounts flipped({required bool toOn}) => MenuCounts(
    all: all,
    on: on + (toOn ? 1 : -1),
    off: off + (toOn ? -1 : 1),
    lowStock: lowStock,
  );
}

/// The list endpoint's answer: rows, counts and the low-stock threshold.
class PartnerMenu {
  const PartnerMenu({
    required this.items,
    required this.counts,
    required this.lowStockThreshold,
  });

  factory PartnerMenu.fromJson(Object? json) {
    final m = asMap(json);
    final meta = m.obj('meta');
    return PartnerMenu(
      items: m.list<PartnerFood>('data', PartnerFood.fromJson),
      counts: MenuCounts.fromJson(meta['counts']),
      lowStockThreshold: meta.req<int>('low_stock_threshold'),
    );
  }

  final List<PartnerFood> items;
  final MenuCounts counts;
  final int lowStockThreshold;
}

/// A tag suggestion from `GET /partner/tags`.
class PartnerTag {
  const PartnerTag({
    required this.name,
    required this.slug,
    required this.foodCount,
  });

  factory PartnerTag.fromJson(Object? json) {
    final m = asMap(json, 'tag');
    return PartnerTag(
      name: m.req<String>('name'),
      slug: m.req<String>('slug'),
      foodCount: m.req<int>('food_count'),
    );
  }

  final String name;
  final String slug;
  final int foodCount;
}

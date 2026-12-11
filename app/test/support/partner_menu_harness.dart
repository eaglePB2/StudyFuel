import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_menu_repository.dart';
import 'package:studyfuel/features/merchant_menu/food_form_screen.dart';
import 'package:studyfuel/features/merchant_menu/merchant_menu_screen.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';

import 'browse_harness.dart';
import 'cart_support.dart';

/// PartnerFood JSON as in docs/api/partner-menu-v1.md.
Map<String, dynamic> foodJson({
  int id = 1,
  String name = 'Nasi Lemak',
  int priceSen = 850,
  int stock = 12,
  bool active = true,
  List<String> tags = const [],
  String? description,
  String? imageUrl,
  String? hiddenReason,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'price_sen': priceSen,
  'stock': stock,
  'is_active': active,
  'low_stock': stock <= 5,
  'image_url': imageUrl,
  'tags': tags,
  'rating_average': null,
  'rating_count': 0,
  'updated_at': '2026-12-02T10:00:00+08:00',
  'admin_hidden': hiddenReason == null
      ? null
      : {'at': '2026-12-03T09:00:00+08:00', 'reason': hiddenReason},
};

PartnerFood food({
  int id = 1,
  String name = 'Nasi Lemak',
  int priceSen = 850,
  int stock = 12,
  bool active = true,
  List<String> tags = const [],
  String? description,
  String? imageUrl,
  String? hiddenReason,
}) => PartnerFood.fromJson(
  foodJson(
    id: id,
    name: name,
    priceSen: priceSen,
    stock: stock,
    active: active,
    tags: tags,
    description: description,
    imageUrl: imageUrl,
    hiddenReason: hiddenReason,
  ),
);

/// Counts as the server computes them (they ignore filter and search).
MenuCounts countsOf(List<PartnerFood> all) => MenuCounts(
  all: all.length,
  on: all.where((f) => f.countsAsOn).length,
  off: all.where((f) => !f.countsAsOn).length,
  lowStock: all.where((f) => f.lowStock).length,
);

/// A [PartnerMenuRepository] holding [items] in memory. Every call is logged
/// and can be replaced by a test through its `on...` callback.
class FakePartnerMenuRepo extends PartnerMenuRepository {
  FakePartnerMenuRepo([List<PartnerFood> items = const []])
    : items = [...items],
      super(Dio());

  List<PartnerFood> items;
  List<PartnerTag> tagPool = const [];

  Future<PartnerMenu> Function(MenuFilter filter, String q)? onList;
  Future<PartnerFood> Function(int id)? onGet;
  Future<PartnerFood> Function(Map<String, dynamic> body)? onCreate;
  Future<PartnerFood> Function(int id, Map<String, dynamic> patch)? onUpdate;
  Future<void> Function(int id)? onDelete;
  Future<PartnerFood> Function(int id, String path, String filename)?
  onUpload;
  Future<PartnerFood> Function(int id)? onRemoveImage;

  final lists = <({MenuFilter filter, String q})>[];
  final created = <Map<String, dynamic>>[];
  final updates = <({int id, Map<String, dynamic> patch})>[];
  final deleted = <int>[];
  final uploads = <({int id, String filename})>[];
  final tagQueries = <String>[];

  /// Create / upload / delete in call order, e.g. `create`, `upload 7`.
  final order = <String>[];

  @override
  Future<PartnerMenu> list({
    MenuFilter filter = MenuFilter.all,
    String q = '',
  }) async {
    lists.add((filter: filter, q: q));
    final custom = onList;
    if (custom != null) return custom(filter, q);
    bool match(PartnerFood f) =>
        (switch (filter) {
          MenuFilter.all => true,
          MenuFilter.on => f.countsAsOn,
          MenuFilter.off => !f.countsAsOn,
          MenuFilter.lowStock => f.lowStock,
        }) &&
        f.name.toLowerCase().contains(q.toLowerCase());
    return PartnerMenu(
      items: items.where(match).toList(),
      counts: countsOf(items),
      lowStockThreshold: 5,
    );
  }

  @override
  Future<PartnerFood> get(int id) async =>
      onGet?.call(id) ?? items.firstWhere((f) => f.id == id);

  @override
  Future<PartnerFood> create(Map<String, dynamic> body) async {
    created.add(body);
    order.add('create');
    final custom = onCreate;
    if (custom != null) return custom(body);
    final f = food(
      id: 100 + created.length,
      name: body['name'] as String,
      priceSen: body['price_sen'] as int,
      stock: body['stock'] as int,
      active: body['is_active'] as bool,
      tags: (body['tags'] as List).cast<String>(),
    );
    items.add(f);
    return f;
  }

  @override
  Future<PartnerFood> update(int id, Map<String, dynamic> patch) async {
    updates.add((id: id, patch: patch));
    final custom = onUpdate;
    if (custom != null) return custom(id, patch);
    final old = items.firstWhere((f) => f.id == id);
    final stock = patch['stock'] as int? ?? old.stock;
    final next = food(
      id: id,
      name: patch['name'] as String? ?? old.name,
      priceSen: patch['price_sen'] as int? ?? old.priceSen,
      stock: stock,
      active: patch['is_active'] as bool? ?? old.isActive,
      tags: old.tags,
    );
    items = [for (final f in items) f.id == id ? next : f];
    return next;
  }

  @override
  Future<void> delete(int id) async {
    deleted.add(id);
    order.add('delete $id');
    await onDelete?.call(id);
    items = [
      for (final f in items)
        if (f.id != id) f,
    ];
  }

  @override
  Future<PartnerFood> uploadImage(
    int id, {
    required String path,
    required String filename,
  }) async {
    uploads.add((id: id, filename: filename));
    order.add('upload $id');
    return onUpload?.call(id, path, filename) ??
        items.firstWhere((f) => f.id == id);
  }

  @override
  Future<PartnerFood> removeImage(int id) async =>
      onRemoveImage?.call(id) ?? items.firstWhere((f) => f.id == id);

  @override
  Future<List<PartnerTag>> tags(String q) async {
    tagQueries.add(q);
    return [
      for (final t in tagPool)
        if (t.name.startsWith(q)) t,
    ];
  }
}

PartnerTag tag(String name, [int count = 1]) =>
    PartnerTag(name: name, slug: name.replaceAll(' ', '-'), foodCount: count);

final pickedPhoto = XFile('food.jpg');

/// Pumps the Menu tab as `/` with the add and edit routes of the real app,
/// the API answered by [repo]. [picker] replaces the photo picker.
Future<GoRouter> pumpMenu(
  WidgetTester tester,
  FakePartnerMenuRepo repo, {
  Size size = portrait,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
  Future<XFile?> Function(ImageSource)? picker,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const MerchantMenuScreen()),
      GoRoute(
        path: Routes.merchantMenuAdd,
        builder: (_, _) => const FoodFormScreen(),
      ),
      GoRoute(
        path: Routes.merchantMenuEditPattern,
        builder: (_, s) =>
            FoodFormScreen.edit(id: int.parse(s.pathParameters['id']!)),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await testPrefs({})),
        partnerMenuRepositoryProvider.overrideWithValue(repo),
        foodImagePickerProvider.overrideWithValue(
          picker ?? (_) async => pickedPhoto,
        ),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: SfTheme.light(),
        darkTheme: SfTheme.dark(),
        themeMode: themeMode,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await settle(tester);
  return router;
}

/// Waits for a route / sheet / snackbar animation to finish.
Future<void> pumpMore(WidgetTester tester) async {
  await settle(tester);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await pumpMore(tester);
}

/// Types into the [SfTextField] with [key] (a form field key).
Future<void> typeKey(WidgetTester tester, String key, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(TextField),
    ),
    text,
  );
  await tester.pump();
}

/// The input of the SfTextField labelled [label].
Finder fieldLabelled(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is SfTextField && w.label == label),
  matching: find.byType(TextField),
);

/// Waits out the 300 ms search / suggestion debounce.
Future<void> pumpDebounce(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 350));
  await settle(tester);
}

/// Opens the add form from the Menu tab.
Future<void> openAddForm(WidgetTester tester) => tapKey(tester, 'menu-add-food');

/// Fills the required fields of the form with valid values.
Future<void> fillForm(
  WidgetTester tester, {
  String name = 'Teh Tarik',
  String price = '2.50',
  String stock = '20',
}) async {
  await typeKey(tester, 'food-name', name);
  await typeKey(tester, 'food-price', price);
  await tester.enterText(
    find.descendant(
      of: find.byKey(const Key('food-stock')),
      matching: find.byType(TextField),
    ),
    stock,
  );
  await tester.pump();
}

/// Taps Save, scrolling nothing: the action bar is always on screen.
Future<void> save(WidgetTester tester) => tapKey(tester, 'food-save');

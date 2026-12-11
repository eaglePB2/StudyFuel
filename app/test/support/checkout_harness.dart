import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/browse/food_details_screen.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/cart/cart_screen.dart';
import 'package:studyfuel/features/cart/cart_state.dart';
import 'package:studyfuel/features/checkout/checkout_screen.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/payment_screen.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';

import 'browse_fixtures.dart';
import 'browse_harness.dart';
import 'cart_support.dart';
import 'checkout_fixtures.dart';
import 'fakes.dart';

class CheckoutHarness {
  const CheckoutHarness(this.container, this.router);

  final ProviderContainer container;
  final GoRouter router;

  CartState get cart => container.read(cartProvider);
}

/// Pumps a small router with the cart tab, checkout and payment routes (menu
/// and cart-from-checkout targets are text stubs), the browse API answered
/// by [browseAdapter], and checkout answered by [repo].
Future<CheckoutHarness> pumpCheckoutApp(
  WidgetTester tester,
  FakeCheckoutRepository repo, {
  CartState? cart,
  String start = '/checkout',
  PaymentWebViewBuilder? webView,
  DateTime Function()? now,
  List<Override> overrides = const [],
  double textScale = 1.0,
  Size size = portrait,
  FakeAdapter? browse,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final prefs = await testPrefs(storedCart(cart ?? cartOf()));
  Widget stub(String name) => Scaffold(body: Center(child: Text(name)));
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(path: '/student/menu', builder: (c, s) => stub('menu page')),
      GoRoute(path: '/student/orders', builder: (c, s) => stub('orders tab')),
      GoRoute(
        path: '/student/orders/:id',
        builder: (c, s) => stub('order ${s.pathParameters['id']}'),
      ),
      GoRoute(path: '/student/cart', builder: (c, s) => const CartScreen()),
      GoRoute(path: '/checkout', builder: (c, s) => const CheckoutScreen()),
      GoRoute(path: '/checkout/pay', builder: (c, s) => const PaymentScreen()),
      GoRoute(
        path: '/foods/:id',
        builder: (c, s) =>
            FoodDetailsScreen(id: int.tryParse(s.pathParameters['id']!)),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      cartOwner(),
      dioProvider.overrideWithValue(browseDio(browse ?? browseAdapter())),
      checkoutRepositoryProvider.overrideWithValue(repo),
      paymentWebViewBuilderProvider.overrideWithValue(webView ?? fakePayPal()),
      if (now != null) clockProvider.overrideWithValue(now),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: SfTheme.light(),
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
  return CheckoutHarness(container, router);
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/redirect.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/admin_placeholder_screen.dart';
import 'package:studyfuel/features/auth/forgot_password_screen.dart';
import 'package:studyfuel/features/auth/login_screen.dart';
import 'package:studyfuel/features/auth/register_screen.dart';
import 'package:studyfuel/features/auth/reset_password_screen.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/splash_screen.dart';
import 'package:studyfuel/features/auth/verify_email_screen.dart';
import 'package:studyfuel/features/browse/food_details_screen.dart';
import 'package:studyfuel/features/browse/home_screen.dart';
import 'package:studyfuel/features/browse/merchant_details_screen.dart';
import 'package:studyfuel/features/browse/search_screen.dart';
import 'package:studyfuel/features/cart/cart_screen.dart';
import 'package:studyfuel/features/checkout/checkout_screen.dart';
import 'package:studyfuel/features/checkout/payment_screen.dart';
import 'package:studyfuel/features/merchant_menu/food_form_screen.dart';
import 'package:studyfuel/features/merchant_menu/merchant_menu_screen.dart';
import 'package:studyfuel/features/merchant_orders/merchant_orders_screen.dart';
import 'package:studyfuel/features/merchant_orders/scanner/merchant_scan_screen.dart';
import 'package:studyfuel/features/merchant_sales/merchant_sales_screen.dart';
import 'package:studyfuel/features/merchant_sales/partner_reviews_screen.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';
import 'package:studyfuel/features/merchant_store/hours_editor_screen.dart';
import 'package:studyfuel/features/merchant_store/merchant_store_screen.dart';
import 'package:studyfuel/features/orders/food_reviews_screen.dart';
import 'package:studyfuel/features/orders/order_details_screen.dart';
import 'package:studyfuel/features/orders/orders_screen.dart';
import 'package:studyfuel/features/profile/change_password_screen.dart';
import 'package:studyfuel/features/profile/edit_profile_screen.dart';
import 'package:studyfuel/features/profile/faq_screen.dart';
import 'package:studyfuel/features/profile/profile_screen.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

StatefulShellBranch _branch(String path, Widget Function() screen) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen())],
    );

/// Route id as a positive int, or null (shown as "no longer available").
int? _positiveInt(String? raw) {
  final n = int.tryParse(raw ?? '');
  return n != null && n > 0 ? n : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (prev, next) {
    // A profile edit must not rebuild the stack.
    if (prev == null || redirectInputsChanged(prev, next)) refresh.value++;
  });

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      session: ref.read(sessionProvider),
      location: state.uri.path,
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => LoginScreen(
          passwordUpdated: state.uri.queryParameters['reset'] == '1',
        ),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.verify,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: Routes.forgot,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.reset,
        builder: (context, state) => ResetPasswordScreen(
          email: state.uri.queryParameters['email'] ?? '',
          codeRequested: state.uri.queryParameters['sent'] == '1',
        ),
      ),
      GoRoute(
        path: Routes.admin,
        builder: (context, state) => const AdminPlaceholderScreen(),
      ),
      // Browse pages sit beside the shell, so a push covers it and Back
      // previews the page underneath. No PopScope on them.
      GoRoute(
        path: Routes.search,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: Routes.merchantDetailsPattern,
        builder: (context, state) =>
            MerchantDetailsScreen(id: _positiveInt(state.pathParameters['id'])),
      ),
      GoRoute(
        path: Routes.foodDetailsPattern,
        builder: (context, state) =>
            FoodDetailsScreen(id: _positiveInt(state.pathParameters['id'])),
      ),
      GoRoute(
        path: Routes.foodReviewsPattern,
        builder: (context, state) =>
            FoodReviewsScreen(id: _positiveInt(state.pathParameters['id'])),
      ),
      GoRoute(
        path: Routes.orderDetailsPattern,
        builder: (context, state) =>
            OrderDetailsScreen(id: _positiveInt(state.pathParameters['id'])),
      ),
      GoRoute(
        path: Routes.studentProfileEdit,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: Routes.studentProfilePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: Routes.studentProfileFaq,
        builder: (context, state) => const FaqScreen(),
      ),
      GoRoute(
        path: Routes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: Routes.checkoutPay,
        builder: (context, state) => const PaymentScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            StudentShell(navigationShell: shell),
        branches: [
          _branch(Routes.studentMenu, HomeScreen.new),
          _branch(Routes.studentOrders, OrdersScreen.new),
          _branch(Routes.studentCart, CartScreen.new),
          _branch(Routes.studentProfile, ProfileScreen.new),
        ],
      ),
      GoRoute(
        path: Routes.merchantProfileEdit,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: Routes.merchantProfilePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: Routes.merchantMenuAdd,
        builder: (context, state) => const FoodFormScreen(),
      ),
      GoRoute(
        path: Routes.merchantMenuEditPattern,
        builder: (context, state) =>
            FoodFormScreen.edit(id: _positiveInt(state.pathParameters['id'])),
      ),
      GoRoute(
        path: Routes.merchantStoreHours,
        builder: (context, state) => const HoursEditorScreen(),
      ),
      GoRoute(
        path: Routes.merchantReviews,
        builder: (context, state) => const PartnerReviewsScreen(),
      ),
      GoRoute(
        path: Routes.merchantScan,
        builder: (context, state) => const MerchantScanScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            MerchantShell(navigationShell: shell),
        branches: [
          _branch(Routes.merchantOrders, MerchantOrdersScreen.new),
          _branch(Routes.merchantMenu, MerchantMenuScreen.new),
          _branch(Routes.merchantSales, MerchantSalesScreen.new),
          _branch(Routes.merchantStore, MerchantStoreScreen.new),
          _branch(Routes.merchantProfile, ProfileScreen.new),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

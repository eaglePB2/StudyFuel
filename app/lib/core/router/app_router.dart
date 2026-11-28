import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/config/app_config.dart';
import 'package:studyfuel/core/router/redirect.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/admin_placeholder_screen.dart';
import 'package:studyfuel/features/auth/login_placeholder_screen.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/cart/cart_screen.dart';
import 'package:studyfuel/features/dev/dev_role_picker_screen.dart';
import 'package:studyfuel/features/menu/menu_screen.dart';
import 'package:studyfuel/features/merchant_menu/merchant_menu_screen.dart';
import 'package:studyfuel/features/merchant_orders/merchant_orders_screen.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';
import 'package:studyfuel/features/orders/orders_screen.dart';
import 'package:studyfuel/features/profile/profile_screen.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

StatefulShellBranch _branch(String path, Widget Function() screen) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen())],
    );

/// Whether the dev role picker is available. Overridable in tests.
final devPickerEnabledProvider = Provider<bool>((ref) => kEnableDevRolePicker);

final routerProvider = Provider<GoRouter>((ref) {
  final devPicker = ref.watch(devPickerEnabledProvider);
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      role: ref.read(sessionProvider).role,
      location: state.uri.path,
      devPickerEnabled: devPicker,
    ),
    routes: [
      // Only registered when enabled: release builds (const flag false) have
      // no picker route and the screen is tree-shaken, not just redirected.
      if (devPicker)
        GoRoute(
          path: Routes.dev,
          builder: (context, state) => const DevRolePickerScreen(),
        ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginPlaceholderScreen(),
      ),
      GoRoute(
        path: Routes.admin,
        builder: (context, state) => const AdminPlaceholderScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            StudentShell(navigationShell: shell),
        branches: [
          _branch(Routes.studentMenu, MenuScreen.new),
          _branch(Routes.studentOrders, OrdersScreen.new),
          _branch(Routes.studentCart, CartScreen.new),
          _branch(Routes.studentProfile, ProfileScreen.new),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            MerchantShell(navigationShell: shell),
        branches: [
          _branch(Routes.merchantOrders, MerchantOrdersScreen.new),
          _branch(Routes.merchantMenu, MerchantMenuScreen.new),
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

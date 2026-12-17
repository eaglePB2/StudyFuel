import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_app_shell.dart';
import 'package:studyfuel/core/components/sf_nav_destination.dart';
import 'package:studyfuel/features/cart/cart_count_provider.dart';

/// Student navigation: Menu / Orders / Cart / Profile.
class StudentShell extends ConsumerWidget {
  const StudentShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = navigationShell.currentIndex;
    final cartCount = ref.watch(cartCountProvider);
    return PopScope(
      // Back from another tab returns to Menu; from Menu it leaves the app.
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: SfAppShell(
        selectedIndex: index,
        onSelect: (i) {
          // A leftover snackbar (e.g. Added to cart) must not cover the new tab.
          if (i != index) ScaffoldMessenger.of(context).clearSnackBars();
          navigationShell.goBranch(i, initialLocation: i == index);
        },
        destinations: [
          const SfNavDestination(
            icon: Icons.restaurant_menu_outlined,
            selectedIcon: Icons.restaurant_menu,
            label: 'Menu',
          ),
          const SfNavDestination(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
            label: 'Orders',
          ),
          SfNavDestination(
            icon: Icons.shopping_cart_outlined,
            selectedIcon: Icons.shopping_cart,
            label: 'Cart',
            badgeCount: cartCount,
          ),
          const SfNavDestination(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Profile',
          ),
        ],
        body: navigationShell,
      ),
    );
  }
}

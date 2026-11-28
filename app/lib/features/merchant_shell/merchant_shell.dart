import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_app_shell.dart';
import 'package:studyfuel/core/components/sf_nav_destination.dart';

/// Merchant navigation: Orders / Menu. Orders is master/detail on wide screens.
class MerchantShell extends StatelessWidget {
  const MerchantShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final index = navigationShell.currentIndex;
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: SfAppShell(
        selectedIndex: index,
        onSelect: (i) =>
            navigationShell.goBranch(i, initialLocation: i == index),
        twoPane: index == 0,
        destinations: const [
          SfNavDestination(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
            label: 'Orders',
          ),
          SfNavDestination(
            icon: Icons.restaurant_menu_outlined,
            selectedIcon: Icons.restaurant_menu,
            label: 'Menu',
          ),
        ],
        body: navigationShell,
      ),
    );
  }
}

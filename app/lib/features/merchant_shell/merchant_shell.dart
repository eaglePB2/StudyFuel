import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_app_shell.dart';
import 'package:studyfuel/core/components/sf_nav_destination.dart';
import 'package:studyfuel/features/merchant_sales/providers/sales_providers.dart';

const _salesIndex = 2;

/// Merchant navigation: Orders / Menu / Sales / Store / Profile. No detail pane: an order is
/// fully shown on its card.
class MerchantShell extends ConsumerWidget {
  const MerchantShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = navigationShell.currentIndex;
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: SfAppShell(
        selectedIndex: index,
        onSelect: (i) {
          // Branches stay mounted, so Sales must be told to refetch (it keeps
          // showing the old numbers meanwhile).
          if (i == _salesIndex) ref.invalidate(salesDashboardProvider);
          navigationShell.goBranch(i, initialLocation: i == index);
        },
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
          SfNavDestination(
            icon: Icons.bar_chart_outlined,
            selectedIcon: Icons.bar_chart,
            label: 'Sales',
          ),
          SfNavDestination(
            icon: Icons.storefront_outlined,
            selectedIcon: Icons.storefront,
            label: 'Store',
          ),
          SfNavDestination(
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

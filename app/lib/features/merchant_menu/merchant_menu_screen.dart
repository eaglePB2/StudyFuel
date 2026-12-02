import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/menu_filter_chips.dart';
import 'package:studyfuel/features/merchant_menu/menu_food_row.dart';
import 'package:studyfuel/features/merchant_menu/partner_menu_messages.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';
import 'package:studyfuel/features/merchant_menu/quick_stock_sheet.dart';

/// Stall Menu tab: search, filter chips, low-stock banner and the food list.
/// Refreshes on open, on pull-down and on return from the form (no polling).
class MerchantMenuScreen extends ConsumerStatefulWidget {
  const MerchantMenuScreen({super.key});

  @override
  ConsumerState<MerchantMenuScreen> createState() => _MerchantMenuScreenState();
}

class _MerchantMenuScreenState extends ConsumerState<MerchantMenuScreen> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  PartnerMenuNotifier get _menu => ref.read(partnerMenuProvider.notifier);

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () => _menu.setQuery(q));
  }

  void _clearFilters() {
    _debounce?.cancel();
    _search.clear();
    unawaited(_menu.setQuery(''));
    unawaited(_menu.setFilter(MenuFilter.all));
  }

  Future<void> _openForm(String location) async {
    await context.push<void>(location);
    if (mounted) unawaited(_menu.refresh());
  }

  Future<void> _toggle(PartnerFood food) async {
    final message = await _menu.toggle(food);
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(partnerMenuProvider);
    final lowBanner = s.counts.lowStock > 0 && s.filter != MenuFilter.lowStock;
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('menu-add-food'),
        onPressed: () => _openForm(Routes.merchantMenuAdd),
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SfSpacing.lg,
              SfSpacing.sm,
              SfSpacing.lg,
              SfSpacing.sm,
            ),
            child: SfSearchBar(
              controller: _search,
              hintText: 'Search your menu',
              onChanged: _onSearch,
            ),
          ),
          MenuFilterChips(
            selected: s.filter,
            counts: s.counts,
            onSelected: _menu.setFilter,
          ),
          if (s.loaded && s.error != null)
            const Padding(
              padding: EdgeInsets.fromLTRB(
                SfSpacing.lg,
                SfSpacing.sm,
                SfSpacing.lg,
                0,
              ),
              child: SfInlineBanner(
                message: 'Offline, pull down to retry',
                variant: SfBannerVariant.info,
              ),
            ),
          if (lowBanner)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SfSpacing.lg,
                SfSpacing.sm,
                SfSpacing.lg,
                0,
              ),
              child: _LowStockBanner(
                count: s.counts.lowStock,
                onTap: () => _menu.setFilter(MenuFilter.lowStock),
              ),
            ),
          const SizedBox(height: SfSpacing.sm),
          Expanded(child: _body(s)),
        ],
      ),
    );
  }

  Widget _body(MenuState s) {
    final error = s.error;
    if (!s.loaded && error == null) {
      return BrowseLoading(
        label: 'Loading your menu',
        child: Column(
          children: [
            for (var i = 0; i < 5; i++)
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SfSpacing.lg,
                  vertical: SfSpacing.xs,
                ),
                child: SfSkeleton.box(height: 72),
              ),
          ],
        ),
      );
    }
    if (!s.loaded && error != null) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: SfErrorState(
          message: PartnerMenuMessages.messageFor(error),
          onRetry: _menu.refresh,
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _menu.refresh,
      child: s.items.isEmpty
          ? LayoutBuilder(
              builder: (context, c) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [SizedBox(height: c.maxHeight, child: _empty(s))],
              ),
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              // Clear of the FAB.
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: s.items.length,
              itemBuilder: (context, i) {
                final food = s.items[i];
                return MenuFoodRow(
                  food: food,
                  busy: s.busy.contains(food.id),
                  onToggle: () => _toggle(food),
                  onEdit: () => _openForm(Routes.merchantMenuEdit(food.id)),
                  onQuickStock: () => showQuickStockSheet(context, food),
                );
              },
            ),
    );
  }

  Widget _empty(MenuState s) {
    if (s.filter == MenuFilter.all && s.q.isEmpty) {
      return SfEmptyState(
        icon: Icons.restaurant_menu,
        title: 'No food yet',
        message: 'Add what your stall sells so students can order it.',
        actionLabel: 'Add food',
        onAction: () => _openForm(Routes.merchantMenuAdd),
      );
    }
    return SfEmptyState(
      icon: Icons.search_off,
      title: 'Nothing matches',
      message: 'Try another search or filter.',
      actionLabel: 'Clear filters',
      onAction: _clearFilters,
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  const _LowStockBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = count == 1
        ? '1 food low on stock'
        : '$count foods low on stock';
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: label,
      hint: 'Shows the low stock foods',
      onTap: onTap,
      child: InkWell(
        key: const Key('menu-low-stock-banner'),
        onTap: onTap,
        child: ExcludeSemantics(
          child: SfInlineBanner(
            message: label,
            variant: SfBannerVariant.warning,
          ),
        ),
      ),
    );
  }
}

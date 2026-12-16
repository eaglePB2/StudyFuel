import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/home_partners_section.dart';
import 'package:studyfuel/features/browse/home_popular_foods_section.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// Student Menu tab: search entry, partners, popular foods. Each section
/// loads, fails and retries on its own; pulling down refreshes both.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) {
    ref
      ..invalidate(merchantsProvider)
      ..invalidate(popularFoodsProvider);
    // A failing section shows its own error; the refresh itself never throws.
    Future<void> settled(Future<Object?> f) => f.then((_) {}, onError: (_) {});
    return Future.wait([
      settled(ref.read(merchantsProvider.future)),
      settled(ref.read(popularFoodsProvider.future)),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const SfBrandLogo(brand: SfBrand.studyfuel)),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: SfSpacing.lg),
          children: [
            _Centered(
              child: Semantics(
                button: true,
                label: 'Search food or stalls',
                onTap: () => context.push(Routes.search),
                excludeSemantics: true,
                child: SfSearchBar(
                  readOnly: true,
                  onTap: () => context.push(Routes.search),
                ),
              ),
            ),
            const SizedBox(height: SfSpacing.xl),
            const _Centered(child: SfSectionHeader(title: 'Our partners')),
            const HomePartnersSection(),
            const SizedBox(height: SfSpacing.xl),
            const _Centered(child: SfSectionHeader(title: 'Popular foods')),
            const _Centered(child: HomePopularFoodsSection()),
          ],
        ),
      ),
    );
  }
}

/// Keeps content readable on wide screens and gives it side padding.
class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
        child: child,
      ),
    ),
  );
}

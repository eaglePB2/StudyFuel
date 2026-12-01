import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Bar pinned under a screen's content for the main action (add to cart,
/// checkout, pay). A top divider separates it from the content; the child is
/// centred up to the content width and kept clear of the system gesture bar.
class SfBottomActionBar extends StatelessWidget {
  const SfBottomActionBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SfSizes.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

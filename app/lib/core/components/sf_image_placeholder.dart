import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// Neutral image slot (icon on a tonal fill). No network images are used.
class SfImagePlaceholder extends StatelessWidget {
  const SfImagePlaceholder({required this.icon, this.size = 80, super.key});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: SfRadius.mdAll,
          ),
          child: Icon(
            icon,
            size: SfSizes.iconLg,
            color: scheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

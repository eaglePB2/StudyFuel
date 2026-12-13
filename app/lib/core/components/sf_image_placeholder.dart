import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// Neutral image slot (icon on a tonal fill), shown for a null url, while
/// loading and on error; photos come from SfNetworkImage.
class SfImagePlaceholder extends StatelessWidget {
  const SfImagePlaceholder({
    required this.icon,
    this.size = 80,
    this.width,
    super.key,
  });

  final IconData icon;

  /// Height (and width, unless [width] is given).
  final double size;

  /// Overrides the width for a wide slot (e.g. `double.infinity`).
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox(
        width: width ?? size,
        height: size,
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

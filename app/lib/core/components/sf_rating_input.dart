import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// 1-5 star rating. [onChanged] null = read-only display.
///
/// Contrast: a filled star is amber with a dark (onSurface) outline; an empty
/// star is just the outline. The outline gives the >=3:1 non-text contrast the
/// amber fill alone cannot (amber on a light surface is under 2:1), and fill
/// vs no fill means state is not colour-only.
class SfRatingInput extends StatelessWidget {
  const SfRatingInput({
    required this.value,
    this.onChanged,
    this.starSize = SfSizes.iconLg,
    this.itemName,
    super.key,
  });

  /// 0 (unrated) to 5.
  final int value;
  final ValueChanged<int>? onChanged;
  final double starSize;

  /// What is being rated; read out with the rating so repeated inputs on one
  /// screen are told apart. Null keeps the generic labels.
  final String? itemName;

  static const int maxStars = 5;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final scheme = Theme.of(context).colorScheme;
    final amber = context.sf.pending.bg;

    Widget star(int i) {
      final filled = i <= value;
      final glyph = Stack(
        alignment: Alignment.center,
        children: [
          if (filled) Icon(Icons.star_rounded, size: starSize, color: amber),
          Icon(
            Icons.star_border_rounded,
            size: starSize,
            color: filled ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ],
      );
      if (onChanged == null) return glyph;
      return Semantics(
        button: true,
        selected: filled,
        label: '$i ${i == 1 ? 'star' : 'stars'}',
        excludeSemantics: true,
        onTap: () => onChanged(i),
        child: InkResponse(
          onTap: () => onChanged(i),
          radius: SfSizes.minTouchTarget / 2,
          child: SizedBox.square(
            dimension: starSize < SfSizes.minTouchTarget
                ? SfSizes.minTouchTarget
                : starSize,
            child: Center(child: glyph),
          ),
        ),
      );
    }

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 1; i <= maxStars; i++) star(i)],
    );
    if (onChanged != null) {
      return Semantics(
        container: true,
        label: itemName == null
            ? 'Rating, $value of $maxStars'
            : 'Rate $itemName, $value of $maxStars stars',
        child: row,
      );
    }
    return Semantics(
      label: [
        if (itemName != null) '$itemName: ',
        value == 0 ? 'Not rated' : 'Rated $value out of $maxStars',
      ].join(),
      excludeSemantics: true,
      child: row,
    );
  }
}

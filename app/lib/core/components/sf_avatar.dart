import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// Round profile photo of [size]; shows the initials of [name] on the brand
/// fill when there is no [imageUrl] or it cannot load. With [onTap] it is a
/// button with a small edit badge.
class SfAvatar extends StatelessWidget {
  const SfAvatar({
    required this.name,
    required this.semanticLabel,
    this.imageUrl,
    this.size = 80,
    this.onTap,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final VoidCallback? onTap;

  /// Announced by screen readers, e.g. "Profile photo. Double tap to change".
  final String semanticLabel;

  /// Up to two initials: first letters of the first and last word.
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    final letters = [words.first, if (words.length > 1) words.last];
    return letters.map((w) => String.fromCharCode(w.runes.first)).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = ColoredBox(
      color: context.sf.ready.bg,
      child: Center(
        child: Text(
          initials(name),
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: context.sf.ready.fg,
            fontSize: size * 0.36,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    final url = imageUrl;
    final disc = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
    return Semantics(
      container: true, // else it merges into the name and email beside it
      label: semanticLabel,
      image: true,
      button: onTap != null,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              disc,
              if (onTap != null)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.surface, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.edit,
                        size: SfSizes.iconSm - 4,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

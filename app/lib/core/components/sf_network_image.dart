import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_image_placeholder.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';

/// A photo from [url] in a fixed [size] slot (same size as
/// [SfImagePlaceholder]). The placeholder shows on a null/empty url, while
/// loading and on error, so the layout never jumps.
///
/// Silent for screen readers (the card around it announces the name), unless
/// [semanticLabel] is given.
class SfNetworkImage extends StatelessWidget {
  const SfNetworkImage({
    required this.fallbackIcon,
    this.url,
    this.provider,
    this.size = 80,
    this.width,
    this.semanticLabel,
    super.key,
  });

  final String? url;

  /// Overrides [url] with a ready image source (Widgetbook, tests).
  final ImageProvider? provider;
  final IconData fallbackIcon;

  /// Height (and width, unless [width] is given).
  final double size;

  /// Overrides the width for a wide slot (e.g. `double.infinity`).
  final double? width;
  final String? semanticLabel;

  ImageProvider? get _source {
    if (provider != null) return provider;
    final u = url;
    return u == null || u.isEmpty ? null : NetworkImage(u);
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = SfImagePlaceholder(
      icon: fallbackIcon,
      size: size,
      width: width,
    );
    final source = _source;
    if (source == null) return placeholder;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: width ?? size,
        height: size,
        child: LayoutBuilder(
          builder: (context, box) => ClipRRect(
            borderRadius: SfRadius.mdAll,
            child: Image(
              image: _decodeAt(source, box.maxWidth, dpr),
              fit: BoxFit.cover,
              frameBuilder: (_, child, frame, _) =>
                  frame == null ? placeholder : child,
              errorBuilder: (_, _, _) => placeholder,
            ),
          ),
        ),
      ),
    );
  }

  /// Decodes the source's larger side to at most the slot's larger side, at
  /// the source's own aspect ratio (never stretched; BoxFit.cover crops).
  ImageProvider _decodeAt(ImageProvider source, double slotWidth, double dpr) {
    final longest = slotWidth.isFinite && slotWidth > size ? slotWidth : size;
    final px = (longest * dpr).round();
    return ResizeImage(
      source,
      width: px,
      height: px,
      policy: ResizeImagePolicy.fit,
    );
  }
}

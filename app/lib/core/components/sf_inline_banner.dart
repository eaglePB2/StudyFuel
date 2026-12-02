import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_banner_variant.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Inline message with an icon and text (never colour alone). It is a live
/// region, so a screen reader announces it when it appears.
class SfInlineBanner extends StatelessWidget {
  const SfInlineBanner({
    required this.message,
    this.variant = SfBannerVariant.error,
    super.key,
  });

  final String message;
  final SfBannerVariant variant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg, IconData icon) = switch (variant) {
      SfBannerVariant.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
      SfBannerVariant.success => (
        context.sf.ready.bg,
        context.sf.ready.fg,
        Icons.check_circle_outline,
      ),
      SfBannerVariant.info => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.info_outline,
      ),
      SfBannerVariant.warning => (
        context.sf.pending.bg,
        context.sf.pending.fg,
        Icons.warning_amber_rounded,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: SfRadius.mdAll),
        child: Padding(
          padding: const EdgeInsets.all(SfSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(icon, size: SfSizes.iconMd, color: fg),
              ),
              const SizedBox(width: SfSpacing.md),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

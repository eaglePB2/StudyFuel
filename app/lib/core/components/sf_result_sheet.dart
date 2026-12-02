import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_button.dart';
import 'package:studyfuel/core/components/sf_button_variant.dart';
import 'package:studyfuel/core/components/sf_result_tone.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Body of a result bottom sheet: an icon and title in the tone's colour,
/// an optional order (code, customer, items) and up to two actions. A live
/// region, so a screen reader announces it when it opens.
class SfResultSheet extends StatelessWidget {
  const SfResultSheet({
    required this.tone,
    required this.title,
    required this.primaryLabel,
    required this.onPrimary,
    this.message,
    this.code,
    this.customer,
    this.items = const [],
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final SfResultTone tone;
  final String title;
  final String? message;

  /// Order code, shown large.
  final String? code;
  final String? customer;
  final List<({int quantity, String name})> items;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  (SfStatusColor, IconData) _style(BuildContext context) => switch (tone) {
    SfResultTone.success => (context.sf.collected, Icons.check_circle),
    SfResultTone.warning => (context.sf.pending, Icons.warning_amber_rounded),
    SfResultTone.error => (context.sf.cancelled, Icons.error_outline),
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (colors, icon) = _style(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SfSpacing.xl,
          SfSpacing.sm,
          SfSpacing.xl,
          SfSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: BorderRadius.circular(SfSpacing.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(SfSpacing.md),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(icon, size: SfSizes.iconLg, color: colors.fg),
                    ),
                    const SizedBox(width: SfSpacing.md),
                    Expanded(
                      child: Text(
                        title,
                        style: text.titleLarge?.copyWith(
                          color: colors.fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: SfSpacing.md),
              Text(message!, style: text.bodyLarge),
            ],
            if (code != null) ...[
              const SizedBox(height: SfSpacing.lg),
              Text(
                code!,
                style: SfText.tabular(
                  text.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
            if (customer != null) Text(customer!, style: text.titleMedium),
            for (final i in items)
              Text('${i.quantity} x ${i.name}', style: text.titleMedium),
            const SizedBox(height: SfSpacing.xl),
            SfButton(
              label: primaryLabel,
              fullWidth: true,
              minHeight: SfSizes.primaryAction,
              onPressed: onPrimary,
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: SfSpacing.sm),
              SfButton(
                label: secondaryLabel!,
                variant: SfButtonVariant.text,
                fullWidth: true,
                onPressed: onSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_button_variant.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Primary action button. [onPressed] null = disabled. While [isLoading] the
/// label stays laid out (invisible) so the size does not jump, a progress
/// indicator is shown and taps are ignored.
class SfButton extends StatelessWidget {
  const SfButton({
    required this.label,
    required this.onPressed,
    this.variant = SfButtonVariant.filled,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    this.minHeight,
    this.semanticLabel,
    this.semanticHint,
    this.focusNode,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final SfButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  /// Stretch to the available width.
  final bool fullWidth;

  /// Taller than the 48 dp default, e.g. [SfSizes.primaryAction] for a stall
  /// cook's main action. Grows with the text scale.
  final double? minHeight;

  /// Screen-reader name when the visible [label] is not enough out of context
  /// (e.g. "Edit rating for Nasi Lemak"). Replaces the label in semantics.
  final String? semanticLabel;

  /// Screen-reader hint, e.g. why the button is disabled.
  final String? semanticHint;

  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    // A no-op keeps the enabled colours while loading but swallows taps.
    final VoidCallback? effective = onPressed == null
        ? null
        : (isLoading ? () {} : onPressed);
    final content = Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: !isLoading,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: SfSizes.iconSm),
                const SizedBox(width: SfSpacing.sm),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
        ),
        if (isLoading)
          Builder(
            builder: (context) => SizedBox.square(
              dimension: SfSizes.iconSm,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: IconTheme.of(context).color,
              ),
            ),
          ),
      ],
    );
    final Widget button = switch (variant) {
      SfButtonVariant.filled => FilledButton(
        onPressed: effective,
        focusNode: focusNode,
        child: content,
      ),
      SfButtonVariant.tonal => FilledButton.tonal(
        onPressed: effective,
        focusNode: focusNode,
        child: content,
      ),
      SfButtonVariant.outlined => OutlinedButton(
        onPressed: effective,
        focusNode: focusNode,
        child: content,
      ),
      SfButtonVariant.text => TextButton(
        onPressed: effective,
        focusNode: focusNode,
        child: content,
      ),
    };
    final named = semanticLabel;
    final sized = fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
    return Semantics(
      container: true,
      label: isLoading ? '${named ?? label}, loading' : named,
      hint: semanticHint,
      // A custom name replaces the visible label, so rebuild the button node.
      excludeSemantics: named != null,
      button: named != null,
      enabled: named != null ? effective != null : null,
      onTap: named != null ? effective : null,
      child: minHeight == null
          ? sized
          : ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight!),
              child: sized,
            ),
    );
  }
}

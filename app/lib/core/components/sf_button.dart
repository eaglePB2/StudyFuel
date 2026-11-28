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
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final SfButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  /// Stretch to the available width.
  final bool fullWidth;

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
        child: content,
      ),
      SfButtonVariant.tonal => FilledButton.tonal(
        onPressed: effective,
        child: content,
      ),
      SfButtonVariant.outlined => OutlinedButton(
        onPressed: effective,
        child: content,
      ),
      SfButtonVariant.text => TextButton(onPressed: effective, child: content),
    };
    return Semantics(
      container: true,
      label: isLoading ? '$label, loading' : null,
      child: fullWidth
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
  }
}

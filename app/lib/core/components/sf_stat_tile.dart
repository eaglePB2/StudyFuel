import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// A number to read at a glance: small label, large value, and an optional
/// comparison line (an [SfDelta]). One screen-reader node. The value shrinks
/// rather than overflows at large text sizes.
class SfStatTile extends StatelessWidget {
  const SfStatTile({
    required this.label,
    required this.value,
    this.delta,
    super.key,
  });

  final String label;
  final String value;
  final Widget? delta;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SfSpacing.md),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: text.bodyMedium?.copyWith(
                  color: context.sf.textSecondary,
                ),
              ),
              const SizedBox(height: SfSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: SfText.tabular(
                    text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (delta != null) ...[
                const SizedBox(height: SfSpacing.xs),
                delta!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

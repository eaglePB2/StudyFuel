import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Empty-state style screen used until a feature is built.
class FeaturePlaceholder extends StatelessWidget {
  const FeaturePlaceholder({
    required this.title,
    required this.message,
    this.extras = const [],
    super.key,
  });

  final String title;
  final String message;

  /// Shown under the message (e.g. the dev "Switch role" tile).
  final List<Widget> extras;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: SfSizes.maxContentWidth,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.construction_outlined,
                    size: 64,
                    color: context.sf.textSecondary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(SfSpacing.xl),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: context.sf.textSecondary),
                  ),
                ),
                ...extras,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Themed page background for a use case: padded, optionally scrollable.
class Stage extends StatelessWidget {
  const Stage({
    required this.child,
    this.scroll = false,
    this.center = true,
    super.key,
  });

  final Widget child;
  final bool scroll;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.all(SfSpacing.lg),
      child: child,
    );
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SizedBox.expand(
        child: scroll
            ? SingleChildScrollView(child: body)
            : (center
                  ? Center(child: SingleChildScrollView(child: body))
                  : body),
      ),
    );
  }
}

/// A small caption above a sample.
class StageLabel extends StatelessWidget {
  const StageLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: SfSpacing.lg, bottom: SfSpacing.sm),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Section heading, announced as a header by screen readers.
class SfSectionHeader extends StatelessWidget {
  const SfSectionHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SfSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

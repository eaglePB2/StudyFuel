import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/profile/faq_data.dart';

/// Expandable questions and answers.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
          child: ListView(
            children: [
              for (final e in faqEntries)
                ExpansionTile(
                  minTileHeight: SfSizes.minTouchTarget,
                  title: Text(e.question, style: text.titleMedium),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: SfSpacing.lg,
                  ),
                  expandedAlignment: Alignment.centerLeft,
                  childrenPadding: const EdgeInsets.fromLTRB(
                    SfSpacing.lg,
                    0,
                    SfSpacing.lg,
                    SfSpacing.lg,
                  ),
                  children: [
                    Text(
                      e.answer,
                      style: text.bodyLarge?.copyWith(
                        color: context.sf.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/profile/data/faq.dart';
import 'package:studyfuel/features/profile/providers/profile_providers.dart';

/// Expandable questions and answers, grouped by category.
class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  static Widget _entry(BuildContext context, FaqEntry e) {
    final text = Theme.of(context).textTheme;
    return ExpansionTile(
      minTileHeight: SfSizes.minTouchTarget,
      title: Text(e.question, style: text.titleMedium),
      tilePadding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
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
          style: text.bodyLarge?.copyWith(color: context.sf.textSecondary),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, List<FaqCategory> categories) => ListView(
    children: [
      for (final c in categories) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SfSpacing.lg,
            SfSpacing.lg,
            SfSpacing.lg,
            0,
          ),
          child: SfSectionHeader(title: c.name),
        ),
        for (final e in c.entries) _entry(context, e),
      ],
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = ref
        .watch(faqProvider)
        .when(
          data: (categories) => categories.isEmpty
              ? const SfEmptyState(
                  icon: Icons.help_outline,
                  title: 'No questions yet',
                )
              : _list(context, categories),
          loading: () => const BrowseLoading(
            label: 'Loading FAQ',
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => SfErrorState(
            message: messageFor(ApiException.of(e)),
            onRetry: () => ref.invalidate(faqProvider),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
          child: body,
        ),
      ),
    );
  }
}

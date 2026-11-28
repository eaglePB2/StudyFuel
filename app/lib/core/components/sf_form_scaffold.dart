import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Page for a single-column form: a scrolling body and an action area pinned
/// to the bottom (thumb reach). The body shrinks above the keyboard and the
/// action area stays visible. Content is capped at [SfSizes.maxContentWidth].
class SfFormScaffold extends StatelessWidget {
  const SfFormScaffold({
    required this.title,
    required this.children,
    required this.actions,
    this.subtitle,
    this.banner,
    this.showWordmark = true,
    this.showBack = false,
    super.key,
  });

  /// Page heading.
  final String title;
  final String? subtitle;

  /// Form content, laid out in one column.
  final List<Widget> children;

  /// Pinned under the body, below [banner].
  final List<Widget> actions;

  /// Message above [actions], e.g. an `SfInlineBanner`.
  final Widget? banner;

  /// Text wordmark "Studyfuel" above the heading.
  final bool showWordmark;

  /// Shows a back arrow in the app bar.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget capped(Widget child) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
        child: child,
      ),
    );
    return Scaffold(
      appBar: showBack
          ? AppBar(
              leading: const BackButton(),
              backgroundColor: scheme.surface,
              elevation: 0,
              scrolledUnderElevation: 0,
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(SfSpacing.xl),
                child: capped(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showWordmark) ...[
                        ExcludeSemantics(
                          child: Text(
                            'Studyfuel',
                            style: text.titleLarge?.copyWith(
                              color: context.sf.brandBlue,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: SfSpacing.xl),
                      ],
                      Semantics(
                        header: true,
                        child: Text(title, style: text.headlineMedium),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: SfSpacing.sm),
                        Text(
                          subtitle!,
                          style: text.bodyLarge?.copyWith(
                            color: context.sf.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: SfSpacing.xl),
                      for (var i = 0; i < children.length; i++) ...[
                        if (i > 0) const SizedBox(height: SfSpacing.lg),
                        children[i],
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SfSpacing.xl,
                SfSpacing.sm,
                SfSpacing.xl,
                SfSpacing.lg,
              ),
              child: capped(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (banner != null) ...[
                      banner!,
                      const SizedBox(height: SfSpacing.md),
                    ],
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(height: SfSpacing.sm),
                      actions[i],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

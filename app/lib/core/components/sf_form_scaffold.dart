import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_brand.dart';
import 'package:studyfuel/core/components/sf_brand_logo.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Page for a single-column form: content with an action area at the bottom
/// (thumb reach) when there is room. When height is tight (keyboard, large
/// text, landscape) the actions scroll with the content, so they stay
/// reachable. Content is capped at [SfSizes.maxContentWidth].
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

  /// Bottom of the page (scrolls with the content when tight), below [banner].
  final List<Widget> actions;

  /// Message above [actions], e.g. an `SfInlineBanner`.
  final Widget? banner;

  /// StudyFuel wordmark logo above the heading.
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
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              SfSpacing.xl,
              SfSpacing.xl,
              SfSpacing.xl,
              SfSpacing.lg,
            ),
            // One layout: the actions sit at the bottom while there is room
            // and scroll with the content when there is not (keyboard, large
            // text, landscape).
            child: capped(
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0,
                    viewport.maxHeight - SfSpacing.xl - SfSpacing.lg,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showWordmark) ...[
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: SfBrandLogo(
                            brand: SfBrand.studyfuel,
                            height: 32,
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
                      const Spacer(),
                      const SizedBox(height: SfSpacing.lg),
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
            ),
          ),
        ),
      ),
    );
  }
}

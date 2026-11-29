import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_messages.dart';

/// Compact error for one section of a screen (banner plus retry), so a
/// failing call does not blank the rest of the page.
class BrowseSectionError extends StatelessWidget {
  const BrowseSectionError({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SfInlineBanner(
          message: BrowseMessages.messageFor(ApiException.of(error)),
        ),
        const SizedBox(height: SfSpacing.sm),
        SfButton(
          label: 'Try again',
          icon: Icons.refresh,
          variant: SfButtonVariant.text,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

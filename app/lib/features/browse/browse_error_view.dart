import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/browse_messages.dart';

/// Full-area error with typed copy and a retry button, announced as a live
/// region.
class BrowseErrorView extends StatelessWidget {
  const BrowseErrorView({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: SfErrorState(
      message: BrowseMessages.messageFor(ApiException.of(error)),
      onRetry: onRetry,
    ),
  );
}

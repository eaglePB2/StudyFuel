import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';

/// "No longer available" state for a missing shop or food (404, or an id in
/// the link that is not a number).
class BrowseNotFound extends StatelessWidget {
  const BrowseNotFound({required this.title, super.key});

  const BrowseNotFound.shop({super.key})
    : title = 'This shop is no longer available';

  const BrowseNotFound.food({super.key})
    : title = 'This food is no longer available';

  final String title;

  @override
  Widget build(BuildContext context) => SfEmptyState(
    icon: Icons.search_off,
    title: title,
    actionLabel: 'Back to menu',
    onAction: () => context.go(Routes.studentMenu),
  );
}

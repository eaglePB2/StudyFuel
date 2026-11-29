import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/routes.dart';

/// App bar back button. Pops, or goes to the Menu tab when the page was
/// opened from a link and there is nothing to pop.
class BrowseBackButton extends StatelessWidget {
  const BrowseBackButton({super.key});

  @override
  Widget build(BuildContext context) => BackButton(
    onPressed: () =>
        context.canPop() ? context.pop() : context.go(Routes.studentMenu),
  );
}

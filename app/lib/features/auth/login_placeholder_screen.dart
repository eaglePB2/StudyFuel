import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/shared/feature_placeholder.dart';

class LoginPlaceholderScreen extends StatelessWidget {
  const LoginPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'Sign in',
      message: 'Login — coming in P2',
    );
  }
}

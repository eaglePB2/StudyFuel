import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/shared/feature_placeholder.dart';

/// Admins use the AdminFuel web dashboard, not this app.
class AdminPlaceholderScreen extends StatelessWidget {
  const AdminPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholder(
      // The logo replaces the text title; screen readers still hear the name.
      title: Semantics(
        header: true,
        label: 'Studyfuel',
        excludeSemantics: true,
        child: const SfBrandLogo(brand: SfBrand.studyfuel),
      ),
      message: 'Admin uses the web dashboard',
    );
  }
}

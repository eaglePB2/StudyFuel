import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';

/// Placeholder tiles and chart while a range loads.
class SalesSkeleton extends StatelessWidget {
  const SalesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const BrowseLoading(
    label: 'Loading sales',
    child: SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(SfSpacing.lg),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: SfSkeleton.box(height: 96)),
              SizedBox(width: SfSpacing.sm),
              Expanded(child: SfSkeleton.box(height: 96)),
            ],
          ),
          SizedBox(height: SfSpacing.sm),
          Row(
            children: [
              Expanded(child: SfSkeleton.box(height: 96)),
              SizedBox(width: SfSpacing.sm),
              Expanded(child: SfSkeleton.box(height: 96)),
            ],
          ),
          SizedBox(height: SfSpacing.lg),
          SfSkeleton.box(height: 220),
        ],
      ),
    ),
  );
}

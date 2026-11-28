import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfSkeletonComponent() {
  return WidgetbookComponent(
    name: 'Sf Skeleton',
    useCases: [
      WidgetbookUseCase(
        name: 'Box',
        builder: (context) =>
            const Stage(child: SfSkeleton.box(height: 120, width: 240)),
      ),
      WidgetbookUseCase(
        name: 'Line',
        builder: (context) => const Stage(child: SfSkeleton.line(width: 200)),
      ),
      WidgetbookUseCase(
        name: 'Circle',
        builder: (context) => const Stage(child: SfSkeleton.circle(size: 64)),
      ),
      WidgetbookUseCase(
        name: 'Card Placeholder',
        builder: (context) => const Stage(
          child: Row(
            spacing: 12,
            children: [
              SfSkeleton.box(height: 80, width: 80),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    SfSkeleton.line(width: 160),
                    SfSkeleton.line(),
                    SfSkeleton.line(width: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

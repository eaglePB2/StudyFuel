import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfRatingSummaryComponent() {
  return WidgetbookComponent(
    name: 'Sf Rating Summary',
    useCases: [
      WidgetbookUseCase(
        name: 'With Comparison',
        builder: (context) => const Stage(
          child: SfRatingSummary(
            average: 4.4,
            count: 12,
            emptyText: 'No ratings in this period',
            delta: SfDelta(
              text: '+0.3 vs previous 7 days',
              tone: SfDeltaTone.up,
            ),
            footer: 'All time 4.3 (140)',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Earlier Ratings',
        builder: (context) => const Stage(
          child: SfRatingSummary(
            average: 5,
            count: 1,
            emptyText: 'No ratings in this period',
            footer: 'All time 5.0 (1)',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Ratings In Period',
        builder: (context) => const Stage(
          child: SfRatingSummary(
            average: null,
            count: 0,
            emptyText: 'No ratings in this period',
            footer: 'All time 4.3 (140)',
          ),
        ),
      ),
    ],
  );
}

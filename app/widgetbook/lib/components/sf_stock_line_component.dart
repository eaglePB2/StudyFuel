import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfStockLineComponent() {
  return WidgetbookComponent(
    name: 'Sf Stock Line',
    useCases: [
      WidgetbookUseCase(
        name: 'In Stock',
        builder: (context) =>
            const Stage(child: SfStockLine(stock: 12, low: false)),
      ),
      WidgetbookUseCase(
        name: 'Low',
        builder: (context) =>
            const Stage(child: SfStockLine(stock: 3, low: true)),
      ),
      WidgetbookUseCase(
        name: 'Sold Out',
        builder: (context) =>
            const Stage(child: SfStockLine(stock: 0, low: true)),
      ),
    ],
  );
}

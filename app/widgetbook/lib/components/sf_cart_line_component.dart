import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _Interactive extends StatefulWidget {
  const _Interactive({this.name = 'Sample Chicken Rice'});

  final String name;

  @override
  State<_Interactive> createState() => _InteractiveState();
}

class _InteractiveState extends State<_Interactive> {
  int _quantity = 2;
  bool _removed = false;

  @override
  Widget build(BuildContext context) {
    if (_removed) {
      return TextButton(
        onPressed: () => setState(() => _removed = false),
        child: const Text('Removed. Undo'),
      );
    }
    return SfCartLine(
      name: widget.name,
      unitPriceSen: 850,
      quantity: _quantity,
      onQuantityChanged: (q) => q == 0
          ? setState(() => _removed = true)
          : setState(() => _quantity = q),
      onRemove: () => setState(() => _removed = true),
    );
  }
}

WidgetbookComponent sfCartLineComponent() {
  return WidgetbookComponent(
    name: 'Sf Cart Line',
    useCases: [
      WidgetbookUseCase(
        name: 'Interactive',
        builder: (context) => const Stage(child: _Interactive()),
      ),
      WidgetbookUseCase(
        name: 'Long Name',
        builder: (context) => const Stage(
          child: _Interactive(
            name: 'Sample Extra Large Spicy Chicken Rice With Fried Egg',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'At Maximum',
        builder: (context) => Stage(
          child: SfCartLine(
            name: 'Sample Chicken Rice',
            unitPriceSen: 850,
            quantity: 20,
            onQuantityChanged: (_) {},
            onRemove: () {},
          ),
        ),
      ),
    ],
  );
}

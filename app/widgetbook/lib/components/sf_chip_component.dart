import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/demo_data.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _FilterRow extends StatefulWidget {
  const _FilterRow({required this.tags});

  final List<String> tags;

  @override
  State<_FilterRow> createState() => _FilterRowState();
}

class _FilterRowState extends State<_FilterRow> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in widget.tags)
          SfChip(
            label: t,
            selected: _selected.contains(t),
            onSelected: (on) =>
                setState(() => on ? _selected.add(t) : _selected.remove(t)),
          ),
      ],
    );
  }
}

WidgetbookComponent sfChipComponent() {
  final tag = DemoData.merchants.first.tags.first;
  return WidgetbookComponent(
    name: 'Sf Chip',
    useCases: [
      WidgetbookUseCase(
        name: 'Unselected',
        builder: (context) => Stage(
          child: SfChip(label: tag, selected: false, onSelected: (_) {}),
        ),
      ),
      WidgetbookUseCase(
        name: 'Selected',
        builder: (context) => Stage(
          child: SfChip(label: tag, selected: true, onSelected: (_) {}),
        ),
      ),
      WidgetbookUseCase(
        name: 'Disabled',
        builder: (context) =>
            Stage(child: SfChip(label: tag, selected: false, onSelected: null)),
      ),
      WidgetbookUseCase(
        name: 'With Icon',
        builder: (context) => Stage(
          child: SfChip(
            label: tag,
            icon: Icons.local_fire_department,
            selected: true,
            onSelected: (_) {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Plain',
        builder: (context) => Stage(child: SfChip.plain(label: tag)),
      ),
      WidgetbookUseCase(
        name: 'Filter Row',
        builder: (context) =>
            Stage(child: _FilterRow(tags: DemoData.merchants.last.tags)),
      ),
    ],
  );
}

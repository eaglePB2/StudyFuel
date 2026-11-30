import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/components/sf_app_shell.dart';
import 'package:studyfuel/core/components/sf_nav_destination.dart';
import 'package:studyfuel_widgetbook/support/demo_data.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

const _destinations = [
  SfNavDestination(
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront,
    label: 'Menu',
  ),
  SfNavDestination(
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    label: 'Orders',
    badgeCount: 1,
  ),
  SfNavDestination(
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
    label: 'Profile',
  ),
];

class _ShellDemo extends StatefulWidget {
  const _ShellDemo({required this.twoPane});

  final bool twoPane;

  @override
  State<_ShellDemo> createState() => _ShellDemoState();
}

class _ShellDemoState extends State<_ShellDemo> {
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    return SfAppShell(
      destinations: _destinations,
      selectedIndex: _index,
      onSelect: (i) => setState(() => _index = i),
      twoPane: widget.twoPane,
      secondaryPane: widget.twoPane
          ? const Center(child: SfQrPanel(data: 'DEMO-1042', maxSize: 200))
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final o in DemoData.orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SfOrderCard(
                orderCode: o.code,
                merchantName: o.merchantName,
                itemsSummary: o.itemsSummary,
                totalSen: o.totalSen,
                status: o.status,
                timeLabel: o.timeLabel,
                onTap: () {},
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders the shell at a fixed logical size (independent of the viewport
/// addon), scaled down to fit, so each breakpoint is shown deterministically.
Widget _framed(double width, double height, {bool twoPane = false}) {
  return Stage(
    center: false,
    child: FittedBox(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        height: height,
        child: _ShellDemo(twoPane: twoPane),
      ),
    ),
  );
}

WidgetbookComponent sfAppShellComponent() {
  return WidgetbookComponent(
    name: 'Sf App Shell',
    useCases: [
      WidgetbookUseCase(
        name: 'Compact',
        builder: (context) => _framed(400, 760),
      ),
      WidgetbookUseCase(
        name: 'Medium',
        builder: (context) => _framed(720, 760),
      ),
      WidgetbookUseCase(
        name: 'Expanded',
        builder: (context) => _framed(1000, 760),
      ),
      WidgetbookUseCase(
        name: 'Two Pane',
        builder: (context) => _framed(1000, 760, twoPane: true),
      ),
    ],
  );
}

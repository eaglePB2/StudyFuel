import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_nav_destination.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Adaptive navigation shell.
///
/// - under 600dp wide: bottom [NavigationBar]
/// - 600dp and up: [NavigationRail] with labels
/// - [twoPane] and 840dp and up: [body] becomes a list pane next to
///   [secondaryPane] (a placeholder when null)
class SfAppShell extends StatelessWidget {
  const SfAppShell({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.body,
    this.twoPane = false,
    this.secondaryPane,
    super.key,
  }) : assert(destinations.length >= 2, 'Need at least two destinations');

  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = 840;
  static const double listPaneWidth = 360;

  final List<SfNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget body;
  final bool twoPane;
  final Widget? secondaryPane;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < mediumBreakpoint) {
          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: _icon(d, d.icon),
                    selectedIcon: _icon(d, d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          );
        }
        final showSecondary = twoPane && width >= expandedBreakpoint;
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: _icon(d, d.icon),
                      selectedIcon: _icon(d, d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1),
              if (showSecondary) ...[
                SizedBox(width: listPaneWidth, child: body),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: secondaryPane ?? const _DetailPlaceholder()),
              ] else
                Expanded(child: body),
            ],
          ),
        );
      },
    );
  }

  static Widget _icon(SfNavDestination d, IconData data) {
    final count = d.badgeCount ?? 0;
    final icon = Icon(data);
    if (count <= 0) return icon;
    return Badge(label: Text('$count'), child: icon);
  }
}

class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(SfSpacing.xl),
            child: Text(
              'Select an item to see details',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: context.sf.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

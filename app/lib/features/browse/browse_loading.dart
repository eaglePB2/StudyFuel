import 'package:material_ui/material_ui.dart';

/// Wraps skeleton placeholders (which are hidden from screen readers) with a
/// spoken label such as "Loading partners".
class BrowseLoading extends StatelessWidget {
  const BrowseLoading({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, label: label, child: child);
}

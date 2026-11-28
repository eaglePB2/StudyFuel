import 'package:studyfuel_widgetbook/foundations/colors_foundation.dart';
import 'package:studyfuel_widgetbook/foundations/spacing_radius_foundation.dart';
import 'package:studyfuel_widgetbook/foundations/status_overview_foundation.dart';
import 'package:studyfuel_widgetbook/foundations/typography_foundation.dart';
import 'package:widgetbook/widgetbook.dart';

/// Foundations. Each has one use case, so Widgetbook shows it as a leaf:
/// `foundations/colors`, `foundations/typography`,
/// `foundations/spacing-and-radius`, `foundations/status-overview`.
List<WidgetbookNode> foundationComponents() => [
  colorsFoundation(),
  typographyFoundation(),
  spacingRadiusFoundation(),
  statusOverviewFoundation(),
];

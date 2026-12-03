import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// One bar: its height [value], an optional axis [label] (null = none, so the
/// caller picks which bars are named) and the [tooltip] shown on touch.
class SfBar {
  const SfBar({required this.value, required this.tooltip, this.label});

  final double value;
  final String? label;
  final String tooltip;
}

/// Plain bar chart over fl_chart: one brand-blue series, labels only where
/// the bars say so, no y axis (touch a bar for its numbers). Screen readers
/// get [summary] instead of the bars.
class SfBarChart extends StatelessWidget {
  const SfBarChart({
    required this.bars,
    required this.summary,
    this.height = 180,
    super.key,
  });

  final List<SfBar> bars;

  /// Spoken in place of the chart, e.g. totals and the best bar.
  final String summary;
  final double height;

  double get _barWidth => bars.length <= 7 ? 20 : (bars.length <= 24 ? 8 : 5);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final top = bars.fold<double>(0, (m, b) => b.value > m ? b.value : m);
    const none = AxisTitles(sideTitles: SideTitles(showTitles: false));
    return Semantics(
      container: true,
      label: summary,
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: BarChart(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 150),
          BarChartData(
            maxY: top > 0 ? top * 1.15 : 1,
            alignment: BarChartAlignment.spaceAround,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(
              border: Border(bottom: BorderSide(color: scheme.outline)),
            ),
            titlesData: FlTitlesData(
              leftTitles: none,
              rightTitles: none,
              topTitles: none,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 1,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: SfSpacing.xs),
                    child: Text(
                      bars[value.toInt()].label ?? '',
                      style: text.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                fitInsideHorizontally: true,
                getTooltipColor: (_) => scheme.inverseSurface,
                getTooltipItem: (group, i, rod, r) => BarTooltipItem(
                  bars[i].tooltip,
                  (text.labelLarge ?? const TextStyle()).copyWith(
                    color: scheme.onInverseSurface,
                  ),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < bars.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: bars[i].value,
                      color: scheme.primary,
                      width: _barWidth,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(2),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

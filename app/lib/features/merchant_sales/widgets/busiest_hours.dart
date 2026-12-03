import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_sales/sales_chart_data.dart';

/// "Busiest 12:00–13:00" over a strip of the 24 hours. Nothing when there
/// were no orders.
class BusiestHours extends StatelessWidget {
  const BusiestHours({required this.byHour, super.key});

  final List<int> byHour;

  @override
  Widget build(BuildContext context) {
    final top = busiestHour(byHour);
    if (top == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SfSpacing.lg),
        child: SfHourStrip(
          counts: byHour,
          highlight: top,
          label: 'Busiest ${hourRange(top)}',
        ),
      ),
    );
  }
}

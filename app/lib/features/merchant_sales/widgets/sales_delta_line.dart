import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_delta.dart';

/// [SfDelta] for a [SalesDeltaKind].
class SalesDeltaLine extends StatelessWidget {
  const SalesDeltaLine({required this.kind, required this.text, super.key});

  final SalesDeltaKind kind;
  final String text;

  @override
  Widget build(BuildContext context) => SfDelta(
    text: text,
    tone: switch (kind) {
      SalesDeltaKind.up => SfDeltaTone.up,
      SalesDeltaKind.down => SfDeltaTone.down,
      SalesDeltaKind.flat => SfDeltaTone.flat,
      SalesDeltaKind.fresh => SfDeltaTone.fresh,
    },
  );
}

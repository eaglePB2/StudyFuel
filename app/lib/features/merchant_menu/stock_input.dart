import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

const maxStock = 9999;

/// Stepper plus a typeable value over one [controller] (digits only). An
/// empty or unreadable value counts as 0 for the stepper.
class StockInput extends StatelessWidget {
  const StockInput({
    required this.controller,
    required this.itemLabel,
    this.focusNode,
    this.errorText,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;

  /// Food name, for the stepper's screen-reader label.
  final String itemLabel;
  final FocusNode? focusNode;
  final String? errorText;
  final VoidCallback? onChanged;

  void _set(int v) {
    controller.text = '${v.clamp(0, maxStock)}';
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // Aligns the stepper with the input box, not its error text.
            padding: const EdgeInsets.only(top: SfSpacing.xs),
            child: SfQuantityStepper(
              value: int.tryParse(controller.text) ?? 0,
              max: maxStock,
              itemLabel: itemLabel,
              onChanged: _set,
            ),
          ),
          const SizedBox(width: SfSpacing.md),
          Expanded(
            child: SfTextField(
              label: 'Stock',
              controller: controller,
              focusNode: focusNode,
              errorText: errorText,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              onChanged: (_) => onChanged?.call(),
            ),
          ),
        ],
      ),
    );
  }
}

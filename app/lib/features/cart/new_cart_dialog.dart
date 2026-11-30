import 'package:material_ui/material_ui.dart';

/// Asks whether to drop the cart of another stall. True = start a new cart.
Future<bool> confirmNewCart(
  BuildContext context, {
  required String oldStall,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Start a new cart?'),
      content: Text(
        'Your cart has food from $oldStall. Adding this clears it.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Start new cart'),
        ),
      ],
    ),
  );
  return answer ?? false;
}

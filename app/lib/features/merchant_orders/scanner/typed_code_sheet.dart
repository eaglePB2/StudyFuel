import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_orders/scanner/pickup_code.dart';

/// Asks for the six characters after `SF-`. Returns them normalised, or null
/// when dismissed.
Future<String?> showTypedCodeSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const TypedCodeSheet(),
    );

class TypedCodeSheet extends StatefulWidget {
  const TypedCodeSheet({super.key});

  @override
  State<TypedCodeSheet> createState() => _TypedCodeSheetState();
}

class _TypedCodeSheetState extends State<TypedCodeSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = normalizeTypedCode(_controller.text);
    if (code != null) Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final valid = normalizeTypedCode(_controller.text) != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SfSpacing.xl,
        SfSpacing.sm,
        SfSpacing.xl,
        SfSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Type the order code',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: SfSpacing.lg),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              // 9 = "SF-" plus six, so a pasted full code still fits.
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9-]')),
                LengthLimitingTextInputFormatter(9),
                TextInputFormatter.withFunction(
                  (_, v) => v.copyWith(text: v.text.toUpperCase()),
                ),
              ],
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: const InputDecoration(
                labelText: 'Order code',
                prefixText: 'SF-',
                helperText: 'The six characters after SF-',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: SfSpacing.xl),
            SfButton(
              label: 'Hand over',
              fullWidth: true,
              minHeight: SfSizes.primaryAction,
              onPressed: valid ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}

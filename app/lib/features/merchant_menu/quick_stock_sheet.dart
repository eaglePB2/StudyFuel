import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/partner_menu_messages.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';
import 'package:studyfuel/features/merchant_menu/stock_input.dart';

Future<void> showQuickStockSheet(BuildContext context, PartnerFood food) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => QuickStockSheet(food: food),
    );

/// Sets the absolute stock of one food: stepper, typed value, "Sold out" and
/// "+10" shortcuts. Closes on success; a failure shows inside the sheet.
class QuickStockSheet extends ConsumerStatefulWidget {
  const QuickStockSheet({required this.food, super.key});

  final PartnerFood food;

  @override
  ConsumerState<QuickStockSheet> createState() => _QuickStockSheetState();
}

class _QuickStockSheetState extends ConsumerState<QuickStockSheet> {
  late final TextEditingController _stock = TextEditingController(
    text: '${widget.food.stock}',
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _stock.dispose();
    super.dispose();
  }

  void _set(int v) => _stock.text = '${v.clamp(0, maxStock)}';

  Future<void> _save() async {
    final value = int.tryParse(_stock.text);
    if (value == null || value > maxStock) {
      setState(() => _error = 'Enter a stock from 0 to $maxStock.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(partnerMenuProvider.notifier).setStock(widget.food, value);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = PartnerMenuMessages.messageFor(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          SfSpacing.xl,
          0,
          SfSpacing.xl,
          SfSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                food.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: SfSpacing.md),
            StockInput(controller: _stock, itemLabel: food.name),
            const SizedBox(height: SfSpacing.md),
            Wrap(
              spacing: SfSpacing.sm,
              runSpacing: SfSpacing.sm,
              children: [
                ActionChip(
                  label: const Text('Sold out (0)'),
                  onPressed: _busy ? null : () => _set(0),
                ),
                ActionChip(
                  label: const Text('+10'),
                  onPressed: _busy
                      ? null
                      : () => _set((int.tryParse(_stock.text) ?? 0) + 10),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: SfSpacing.md),
              SfInlineBanner(message: _error!),
            ],
            const SizedBox(height: SfSpacing.lg),
            SfButton(
              label: 'Update stock',
              fullWidth: true,
              isLoading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

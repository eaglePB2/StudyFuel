import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/orders_messages.dart';

/// Rating of one collected order line: stars + optional comment + Save. Once
/// saved it shows the stars and comment with an Edit action. [onSave] throws
/// an [ApiException] on failure; the message shows inline.
class OrderItemRatingLine extends StatefulWidget {
  const OrderItemRatingLine({
    required this.itemName,
    required this.saved,
    required this.onSave,
    super.key,
  });

  /// Food name, so each line's controls are read out with it.
  final String itemName;
  final ItemRating? saved;
  final Future<ItemRating> Function(int stars, String? comment) onSave;

  static const maxComment = 500;

  @override
  State<OrderItemRatingLine> createState() => _OrderItemRatingLineState();
}

class _OrderItemRatingLineState extends State<OrderItemRatingLine> {
  final _comment = TextEditingController();
  ItemRating? _saved;
  int _stars = 0;
  bool _editing = false;
  bool _saving = false;
  String? _error;
  final _editFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _saved = widget.saved;
    _editing = _saved == null;
  }

  @override
  void didUpdateWidget(OrderItemRatingLine old) {
    super.didUpdateWidget(old);
    if (widget.saved != old.saved && widget.saved != null) {
      _saved = widget.saved;
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    _editFocus.dispose();
    super.dispose();
  }

  void _edit() {
    final s = _saved!;
    setState(() {
      _stars = s.stars;
      _comment.text = s.comment ?? '';
      _error = null;
      _editing = true;
    });
  }

  Future<void> _save() async {
    if (_saving || _stars == 0) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final comment = _comment.text.trim();
    try {
      final r = await widget.onSave(_stars, comment.isEmpty ? null : comment);
      if (!mounted) return;
      setState(() {
        _saved = r;
        _editing = false;
      });
      _announceSaved();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _error = OrdersMessages.messageFor(ApiException.of(e)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // The Save button is gone after the rebuild: say it worked, and put focus on
  // the Edit button that replaced it.
  void _announceSaved() {
    SemanticsService.sendAnnouncement(
      View.of(context),
      'Rating saved for ${widget.itemName}',
      Directionality.of(context),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _editFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final saved = _saved;
    if (!_editing && saved != null) return _display(context, saved);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SfRatingInput(
          value: _stars,
          itemName: widget.itemName,
          onChanged: _saving ? null : (v) => setState(() => _stars = v),
        ),
        const SizedBox(height: SfSpacing.sm),
        SfTextField(
          label: 'Comment for ${widget.itemName} (optional)',
          controller: _comment,
          enabled: !_saving,
          maxLines: 3,
          helperText:
              '${_comment.text.length}/${OrderItemRatingLine.maxComment}',
          inputFormatters: [
            LengthLimitingTextInputFormatter(OrderItemRatingLine.maxComment),
          ],
          onChanged: (_) => setState(() {}),
        ),
        if (_error != null) ...[
          const SizedBox(height: SfSpacing.sm),
          SfInlineBanner(message: _error!),
        ],
        const SizedBox(height: SfSpacing.sm),
        SfButton(
          label: 'Save rating',
          semanticLabel: 'Save rating for ${widget.itemName}',
          semanticHint: _stars == 0 ? 'Choose a star rating first' : null,
          isLoading: _saving,
          onPressed: _stars == 0 ? null : _save,
        ),
      ],
    );
  }

  Widget _display(BuildContext context, ItemRating saved) {
    final comment = saved.comment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SfRatingInput(
              value: saved.stars,
              starSize: 20,
              itemName: widget.itemName,
            ),
            const Spacer(),
            SfButton(
              label: 'Edit',
              semanticLabel: 'Edit rating for ${widget.itemName}',
              focusNode: _editFocus,
              variant: SfButtonVariant.text,
              onPressed: _edit,
            ),
          ],
        ),
        if (comment != null)
          Text(
            comment,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.sf.textSecondary,
            ),
          ),
      ],
    );
  }
}

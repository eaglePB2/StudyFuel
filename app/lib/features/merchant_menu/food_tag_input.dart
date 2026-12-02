import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/components/sf_field_error.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';
import 'package:studyfuel/features/merchant_menu/tag_rules.dart';

/// Tags of a food: removable chips ("2 of 5"), a text input, suggestions from
/// the server and "Create 'xyz'" for a tag nobody has used. [errors] are 422
/// messages by chip index; key -1 is a message about the whole list.
class FoodTagInput extends ConsumerStatefulWidget {
  const FoodTagInput({
    required this.tags,
    required this.onChanged,
    this.errors = const {},
    super.key,
  });

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final Map<int, String> errors;

  @override
  ConsumerState<FoodTagInput> createState() => _FoodTagInputState();
}

class _FoodTagInputState extends ConsumerState<FoodTagInput> {
  static const _delay = Duration(milliseconds: 300);

  final _input = TextEditingController();
  Timer? _debounce;

  /// The normalised text the suggestions were asked for.
  String _q = '';
  String? _inputError;

  bool get _full => widget.tags.length >= maxTags;

  @override
  void dispose() {
    _debounce?.cancel();
    _input.dispose();
    super.dispose();
  }

  void _typed(String raw) {
    _inputError = null;
    _debounce?.cancel();
    _debounce = Timer(_delay, () {
      if (mounted) setState(() => _q = normaliseTag(raw));
    });
    setState(() {});
  }

  void _add(String raw) {
    final tag = normaliseTag(raw);
    if (tag.isEmpty || _full) return;
    if (!isValidTag(tag)) {
      setState(
        () => _inputError =
            'Use 2 to 24 letters or numbers, with single spaces between words.',
      );
      return;
    }
    _debounce?.cancel();
    _input.clear();
    setState(() {
      _q = '';
      _inputError = null;
    });
    if (!widget.tags.contains(tag)) widget.onChanged([...widget.tags, tag]);
  }

  void _remove(String tag) => widget.onChanged([...widget.tags]..remove(tag));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final typed = normaliseTag(_input.text);
    final fetched = ref.watch(tagSuggestionsProvider(_q)).value;
    final suggestions = [
      for (final t in fetched ?? const <PartnerTag>[])
        if (!widget.tags.contains(t.name)) t,
    ];
    final canCreate =
        typed.isNotEmpty &&
        !_full &&
        !widget.tags.contains(typed) &&
        !suggestions.any((t) => t.name == typed);
    final messages = [...widget.errors.values, ?_inputError];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Tags', style: text.labelLarge)),
            Semantics(
              label: '${widget.tags.length} of $maxTags tags',
              excludeSemantics: true,
              child: Text('${widget.tags.length} of $maxTags'),
            ),
          ],
        ),
        if (widget.tags.isNotEmpty) ...[
          const SizedBox(height: SfSpacing.sm),
          Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.xs,
            children: [
              for (var i = 0; i < widget.tags.length; i++)
                InputChip(
                  key: Key('food-tag-$i'),
                  label: Text(widget.tags[i]),
                  deleteButtonTooltipMessage: 'Remove tag ${widget.tags[i]}',
                  // 48 dp wide here; the padded tap target adds the 48 dp height.
                  deleteIconBoxConstraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 32,
                  ),
                  deleteIcon: Semantics(
                    label: 'Remove tag ${widget.tags[i]}',
                    button: true,
                    excludeSemantics: true,
                    child: const SizedBox(
                      width: 48,
                      child: Icon(Icons.close, size: 18),
                    ),
                  ),
                  onDeleted: () => _remove(widget.tags[i]),
                  side: widget.errors.containsKey(i)
                      ? BorderSide(color: scheme.error, width: 2)
                      : null,
                ),
            ],
          ),
        ],
        const SizedBox(height: SfSpacing.sm),
        SfTextField(
          label: 'Add a tag',
          controller: _input,
          enabled: !_full,
          helperText: _full ? 'Up to $maxTags tags' : null,
          textInputAction: TextInputAction.done,
          onChanged: _typed,
          onSubmitted: _add,
        ),
        for (final m in messages) ...[
          const SizedBox(height: SfSpacing.xs),
          SfFieldError(message: m),
        ],
        if (!_full && (canCreate || suggestions.isNotEmpty)) ...[
          const SizedBox(height: SfSpacing.sm),
          Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.xs,
            children: [
              if (canCreate)
                ActionChip(
                  key: const Key('food-tag-create'),
                  avatar: const Icon(Icons.add),
                  label: Text("Create '$typed'"),
                  onPressed: () => _add(typed),
                ),
              for (final t in suggestions)
                ActionChip(
                  key: Key('food-tag-suggestion-${t.slug}'),
                  label: Text('${t.name} (${t.foodCount})'),
                  onPressed: () => _add(t.name),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

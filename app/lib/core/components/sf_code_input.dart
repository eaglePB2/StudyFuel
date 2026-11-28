import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_field_error.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// One-time code entry shown as [length] cells. A single real (visually
/// transparent) numeric TextField sits over the cells, so paste, autofill from
/// email and the keyboard all work. [onCompleted] fires when the last digit is
/// entered.
class SfCodeInput extends StatefulWidget {
  const SfCodeInput({
    this.controller,
    this.focusNode,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.errorText,
    this.isError = false,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction,
    this.semanticLabel = 'Verification code',
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  /// Shown under the cells with an icon; implies the error state.
  final String? errorText;

  /// Error state (red border) without a message of its own.
  final bool isError;
  final bool enabled;
  final bool autofocus;
  final TextInputAction? textInputAction;

  /// Accessible name; the digit count is appended.
  final String semanticLabel;

  @override
  State<SfCodeInput> createState() => _SfCodeInputState();
}

class _SfCodeInputState extends State<SfCodeInput> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
    _focus.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SfCodeInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _focus.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _changed(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = _controller.text;
    final hasError = widget.isError || widget.errorText != null;
    final focused = _focus.hasFocus;
    final activeIndex = text.length < widget.length
        ? text.length
        : widget.length - 1;

    final cells = <Widget>[];
    for (var i = 0; i < widget.length; i++) {
      if (i > 0) cells.add(const SizedBox(width: SfSpacing.sm));
      final active = focused && i == activeIndex;
      final borderColor = hasError
          ? scheme.error
          : (active ? scheme.primary : scheme.outline);
      cells.add(
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SfSizes.minTouchTarget + SfSpacing.sm,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.enabled
                    ? scheme.surfaceContainerHighest
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: SfRadius.mdAll,
                border: Border.all(
                  color: borderColor,
                  width: active || hasError ? 2 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  i < text.length ? text[i] : '',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final field = TextField(
      controller: _controller,
      focusNode: _focus,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.number,
      textInputAction: widget.textInputAction,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(widget.length),
      ],
      onChanged: _changed,
      showCursor: false,
      enableSuggestions: false,
      autocorrect: false,
      // Invisible: the cells above show the digits.
      style: const TextStyle(color: Color(0x00000000)),
      cursorColor: const Color(0x00000000),
      decoration: const InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        counterText: '',
        contentPadding: EdgeInsets.zero,
      ),
    );

    final label =
        '${widget.semanticLabel}, ${text.length} of ${widget.length} digits';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            ExcludeSemantics(child: Row(children: cells)),
            // Transparent text, cursor and selection, but still a real,
            // hit-testable field in the semantics tree (tap, focus, setText),
            // named once by [label].
            Positioned.fill(
              child: DefaultSelectionStyle(
                selectionColor: const Color(0x00000000),
                cursorColor: const Color(0x00000000),
                child: Semantics(label: label, child: field),
              ),
            ),
          ],
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: SfSpacing.xs),
          SfFieldError(message: widget.errorText!),
        ],
      ],
    );
  }
}

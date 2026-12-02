import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_field_error.dart';
import 'package:studyfuel/core/components/sf_label_position.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Text input. Styling comes from the theme's InputDecorationTheme.
/// [obscureToggle] makes it a password field with a show/hide button.
class SfTextField extends StatefulWidget {
  const SfTextField({
    required this.label,
    this.controller,
    this.focusNode,
    this.labelPosition = SfLabelPosition.inside,
    this.hintText,
    this.helperText,
    this.errorText,
    this.obscureToggle = false,
    this.prefixIcon,
    this.prefixText,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.enabled = true,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final SfLabelPosition labelPosition;
  final String? hintText;
  final String? helperText;

  /// Non-null shows the error state and message.
  final String? errorText;

  /// Password field: obscured by default with a visibility toggle.
  final bool obscureToggle;
  final IconData? prefixIcon;

  /// Fixed text before the input, e.g. a currency ("RM").
  final String? prefixText;

  /// Custom trailing widget (ignored when [obscureToggle] is true).
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final int maxLines;

  @override
  State<SfTextField> createState() => _SfTextFieldState();
}

class _SfTextFieldState extends State<SfTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final above = widget.labelPosition == SfLabelPosition.above;
    final Widget? suffix = widget.obscureToggle
        ? IconButton(
            tooltip: _obscured ? 'Show password' : 'Hide password',
            icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _obscured = !_obscured),
          )
        : widget.suffix;
    final field = TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      obscureText: widget.obscureToggle && _obscured,
      maxLines: widget.obscureToggle ? 1 : widget.maxLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        labelText: above ? null : widget.label,
        hintText: widget.hintText,
        helperText: widget.helperText,
        helperMaxLines: 3,
        error: widget.errorText == null
            ? null
            : SfFieldError(message: widget.errorText!),
        errorMaxLines: 3,
        prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
        prefixText: widget.prefixText,
        suffixIcon: suffix,
      ),
    );
    if (!above) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The visual label is hidden from semantics; the field below carries
        // it as its accessible name so there is one linked announcement.
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: context.sf.textSecondary),
          ),
        ),
        const SizedBox(height: SfSpacing.xs),
        Semantics(label: widget.label, textField: true, child: field),
      ],
    );
  }
}

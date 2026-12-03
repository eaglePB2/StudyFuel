import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_field_error.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Two tappable time fields side by side ("Opens" / "Closes"), each opening a
/// picker owned by the caller, with an optional [errorText] under the pair.
/// [from] and [to] are shown as given (`HH:MM`). [semanticPrefix] names the
/// row for a screen reader, e.g. "Monday": "Monday opens 08:00, button".
/// Fields are at least 48 dp tall and grow with the text scale.
class SfTimeRangeRow extends StatelessWidget {
  const SfTimeRangeRow({
    required this.fromLabel,
    required this.toLabel,
    required this.from,
    required this.to,
    required this.onTapFrom,
    required this.onTapTo,
    this.semanticPrefix = '',
    this.errorText,
    super.key,
  });

  final String fromLabel;
  final String toLabel;
  final String from;
  final String to;
  final VoidCallback onTapFrom;
  final VoidCallback onTapTo;
  final String semanticPrefix;
  final String? errorText;

  String _spoken(String label, String value) =>
      '$semanticPrefix $label $value'.trim();

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _TimeField(
                label: fromLabel,
                value: from,
                spoken: _spoken(fromLabel.toLowerCase(), from),
                onTap: onTapFrom,
              ),
            ),
            const SizedBox(width: SfSpacing.md),
            Expanded(
              child: _TimeField(
                label: toLabel,
                value: to,
                spoken: _spoken(toLabel.toLowerCase(), to),
                onTap: onTapTo,
              ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: SfSpacing.xs),
            child: SfFieldError(message: error),
          ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.spoken,
    required this.onTap,
  });

  final String label;
  final String value;
  final String spoken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: spoken,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: SfRadius.smAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SfSizes.minTouchTarget),
          child: InputDecorator(
            decoration: InputDecoration(labelText: label),
            child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ),
      ),
    );
  }
}

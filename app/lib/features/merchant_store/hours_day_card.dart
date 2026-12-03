import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_store/hours_draft.dart';

/// One weekday of the hours editor. Closed days collapse to "Closed". The
/// Monday card also offers [onCopy] ("Copy to all weekdays").
class HoursDayCard extends StatelessWidget {
  const HoursDayCard({
    required this.weekday,
    required this.draft,
    required this.errors,
    required this.onChanged,
    this.onCopy,
    super.key,
  });

  /// 1 = Monday ... 7 = Sunday.
  final int weekday;
  final DayDraft draft;
  final DayErrors errors;
  final ValueChanged<DayDraft> onChanged;
  final VoidCallback? onCopy;

  String get _name => weekdayNames[weekday - 1];

  /// 24 hour clock, whatever the device setting.
  Future<int?> _pick(BuildContext context, int initial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _edit(
    BuildContext context,
    int initial,
    DayDraft Function(int minutes) apply,
  ) async {
    final picked = await _pick(context, initial);
    if (picked != null) onChanged(apply(picked));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final d = draft;
    return Card(
      key: Key('hours-day-$weekday'),
      margin: const EdgeInsets.only(bottom: SfSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(SfSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(_name, style: text.titleMedium),
                      ),
                      if (!d.open)
                        Text(
                          'Closed',
                          style: text.bodyMedium?.copyWith(
                            color: context.sf.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Semantics(
                  label: '$_name open',
                  child: Switch(
                    key: Key('hours-open-$weekday'),
                    value: d.open,
                    onChanged: (v) => onChanged(d.copyWith(open: v)),
                  ),
                ),
              ],
            ),
            if (d.open) ...[
              const SizedBox(height: SfSpacing.sm),
              SfTimeRangeRow(
                fromLabel: 'Opens',
                toLabel: 'Closes',
                from: hm(d.opens),
                to: hm(d.closes),
                semanticPrefix: _name,
                errorText: errors.hours,
                onTapFrom: () =>
                    _edit(context, d.opens, (m) => d.copyWith(opens: m)),
                onTapTo: () =>
                    _edit(context, d.closes, (m) => d.copyWith(closes: m)),
              ),
              SwitchListTile(
                key: Key('hours-break-$weekday'),
                contentPadding: EdgeInsets.zero,
                title: Text('Break', semanticsLabel: '$_name break'),
                value: d.hasBreak,
                onChanged: (v) => onChanged(d.copyWith(hasBreak: v)),
              ),
              if (d.hasBreak)
                SfTimeRangeRow(
                  fromLabel: 'Break starts',
                  toLabel: 'Break ends',
                  from: hm(d.breakStarts),
                  to: hm(d.breakEnds),
                  semanticPrefix: _name,
                  errorText: errors.breakRange,
                  onTapFrom: () => _edit(
                    context,
                    d.breakStarts,
                    (m) => d.copyWith(breakStarts: m),
                  ),
                  onTapTo: () => _edit(
                    context,
                    d.breakEnds,
                    (m) => d.copyWith(breakEnds: m),
                  ),
                ),
              if (onCopy != null) ...[
                const SizedBox(height: SfSpacing.sm),
                SfButton(
                  key: const Key('hours-copy-weekdays'),
                  label: 'Copy to all weekdays',
                  icon: Icons.copy_all_outlined,
                  variant: SfButtonVariant.text,
                  onPressed: onCopy,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

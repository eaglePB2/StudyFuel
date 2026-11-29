import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_hours_row.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Opening hours, one row per open day. Each row is one screen-reader node
/// ("Mon, 08:00–17:00, Break 13:00–14:00"). The day column grows with the
/// text scale and the hours wrap, so nothing clips at 2.0x.
class SfHoursTable extends StatelessWidget {
  const SfHoursTable({required this.rows, super.key});

  final List<SfHoursRow> rows;

  static const double _dayWidth = 48;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dayWidth = MediaQuery.textScalerOf(context).scale(_dayWidth);
    return Column(
      children: [
        for (final r in rows)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: SfSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: dayWidth,
                    child: Text(r.day, style: text.titleSmall),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.hours, style: SfText.tabular(text.bodyLarge)),
                        if (r.breakHours != null)
                          Text(
                            r.breakHours!,
                            style: SfText.tabular(
                              text.bodyMedium?.copyWith(
                                color: context.sf.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

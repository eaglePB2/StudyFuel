import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_status_pill_tone.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Small availability pill (open / closed / sold out): icon AND text, so
/// colour is never the only signal. For order states use `SfStatusBadge`.
class SfStatusPill extends StatelessWidget {
  const SfStatusPill({
    required this.label,
    required this.icon,
    this.tone = SfStatusPillTone.neutral,
    super.key,
  });

  const SfStatusPill.open({super.key})
    : label = 'Open',
      icon = Icons.check_circle,
      tone = SfStatusPillTone.positive;

  const SfStatusPill.closed({super.key})
    : label = 'Closed',
      icon = Icons.schedule,
      tone = SfStatusPillTone.neutral;

  const SfStatusPill.soldOut({super.key})
    : label = 'Sold out',
      icon = Icons.block,
      tone = SfStatusPillTone.neutral;

  final String label;
  final IconData icon;
  final SfStatusPillTone tone;

  /// Stall paused new orders; [backAt] is a clock label like `14:30`.
  static SfStatusPill paused({String? backAt, Key? key}) => SfStatusPill(
    key: key,
    label: backAt == null ? 'Paused' : 'Paused · back at $backAt',
    icon: Icons.pause_circle,
    tone: SfStatusPillTone.warning,
  );

  /// Open or closed, from the server's `is_open_now`.
  static SfStatusPill ofOpen({required bool isOpen, Key? key}) =>
      isOpen ? SfStatusPill.open(key: key) : SfStatusPill.closed(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      SfStatusPillTone.positive => (context.sf.ready.bg, context.sf.ready.fg),
      SfStatusPillTone.warning => (
        context.sf.pending.bg,
        context.sf.pending.fg,
      ),
      SfStatusPillTone.neutral => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: SfRadius.fullAll),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SfSpacing.sm + 2,
            vertical: SfSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: SfSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

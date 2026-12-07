import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_status_pill.dart';
import 'package:studyfuel/core/components/sf_status_pill_tone.dart';

/// "Hidden by admin" pill: icon AND text, so colour is never the only signal.
class SfHiddenByAdminBadge extends StatelessWidget {
  const SfHiddenByAdminBadge({super.key});

  static const label = 'Hidden by admin';

  @override
  Widget build(BuildContext context) => const SfStatusPill(
    label: label,
    icon: Icons.shield_outlined,
    tone: SfStatusPillTone.warning,
  );
}

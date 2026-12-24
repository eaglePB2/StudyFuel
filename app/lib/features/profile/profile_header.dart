import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/orders/orders_format.dart';
import 'package:studyfuel/features/profile/avatar_sheet.dart';
import 'package:studyfuel/features/profile/data/profile_stats.dart';
import 'package:studyfuel/features/profile/providers/profile_providers.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// "7 orders collected · Member since Nov 2026"
String statsLine(ProfileStats s) {
  final since = campusTime(s.memberSince);
  final n = s.ordersCollected;
  return '$n ${n == 1 ? 'order' : 'orders'} collected · '
      'Member since ${_months[since.month - 1]} ${since.year}';
}

/// Avatar, name, email and, with [showStats], the stats line. Stats never block
/// the header: a failure shows nothing (pull to refresh retries).
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({this.showStats = true, super.key});

  /// False for merchants: the stats are about collected student orders.
  final bool showStats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    if (user == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(SfSpacing.xl),
      child: Column(
        children: [
          SfAvatar(
            name: user.name,
            imageUrl: user.avatarUrl,
            semanticLabel: 'Profile photo. Double tap to change it.',
            onTap: () => showAvatarSheet(context),
          ),
          const SizedBox(height: SfSpacing.lg),
          Text(user.name, style: text.titleLarge, textAlign: TextAlign.center),
          Text(
            user.email,
            style: text.bodyMedium?.copyWith(color: context.sf.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: SfSpacing.sm),
          if (showStats)
            ref
                .watch(profileStatsProvider)
                .when(
                  loading: () => const SfSkeleton.line(width: 200),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (s) => Text(
                    statsLine(s),
                    style: text.bodyMedium?.copyWith(
                      color: context.sf.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
        ],
      ),
    );
  }
}

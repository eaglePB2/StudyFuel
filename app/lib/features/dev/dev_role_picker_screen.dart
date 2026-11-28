import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/config/app_config.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// Dev-only entry: pick a role without logging in (real login lands in P2).
class DevRolePickerScreen extends ConsumerWidget {
  const DevRolePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final health = ref.watch(healthProvider);
    final session = ref.read(sessionProvider.notifier);
    const bigButton = Size.fromHeight(SfSizes.minTouchTarget + SfSpacing.md);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SfSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SfSizes.maxContentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Studyfuel',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: SfSpacing.xs),
                  Text(
                    'Developer role picker',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.sf.textSecondary,
                    ),
                  ),
                  const SizedBox(height: SfSpacing.xxl),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: bigButton),
                    onPressed: () => session.signInAs(UserRole.student),
                    child: const Text('Enter as Student'),
                  ),
                  const SizedBox(height: SfSpacing.md),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(minimumSize: bigButton),
                    onPressed: () => session.signInAs(UserRole.merchant),
                    child: const Text('Enter as Merchant'),
                  ),
                  const SizedBox(height: SfSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _HealthChip(health: health),
                      IconButton(
                        tooltip: 'Refresh backend status',
                        onPressed: () => ref.invalidate(healthProvider),
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: SfSpacing.sm),
                  Text(
                    kApiBaseUrl,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: context.sf.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HealthChip extends StatelessWidget {
  const _HealthChip({required this.health});

  final AsyncValue<HealthStatus> health;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (health) {
      AsyncData(value: HealthStatus.ok) => (
        Icons.check_circle_outline,
        'Backend: ok',
      ),
      AsyncData(value: HealthStatus.down) => (
        Icons.error_outline,
        'Backend: down',
      ),
      _ => (Icons.hourglass_empty, 'Backend: checking'),
    };
    return Chip(
      avatar: Icon(icon, size: SfSizes.iconSm),
      label: Text(label),
    );
  }
}

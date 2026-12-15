import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/theme/partner_theme_scope.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/user_role.dart';
import 'package:studyfuel/features/profile/providers/theme_mode_notifier.dart';

class StudyfuelApp extends ConsumerWidget {
  const StudyfuelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPartner = ref.watch(sessionProvider).role == UserRole.merchant;
    return MaterialApp.router(
      title: 'Studyfuel',
      theme: SfTheme.light(),
      darkTheme: SfTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // Transparent bars; icon brightness follows the theme.
        final dark = Theme.of(context).brightness == Brightness.dark;
        final icons = dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: SfPalette.transparent,
            systemNavigationBarColor: SfPalette.transparent,
            systemNavigationBarContrastEnforced: false,
            statusBarIconBrightness: icons,
            systemNavigationBarIconBrightness: icons,
          ),
          child: PartnerThemeScope(
            partner: isPartner,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

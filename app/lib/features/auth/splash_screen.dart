import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_button.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';

/// Shown while the stored session is checked. If the server could not be
/// reached it offers a retry instead (the token is kept).
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      body: Center(
        child: switch (session) {
          SessionStartupError(:final error) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(messageFor(error), textAlign: TextAlign.center),
              ),
              SfButton(
                label: 'Try again',
                onPressed: () => ref.read(sessionProvider.notifier).start(),
              ),
            ],
          ),
          _ => const CircularProgressIndicator(),
        },
      ),
    );
  }
}

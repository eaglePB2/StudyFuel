import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Full-screen wait that cannot be dismissed ("Confirming payment…"). The
/// message is a live region so a screen reader announces it.
class PaymentProgressView extends StatelessWidget {
  const PaymentProgressView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(SfSpacing.lg),
              child: Semantics(
                liveRegion: true,
                container: true,
                label: message,
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: SfSpacing.xl),
                      Text(
                        message,
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

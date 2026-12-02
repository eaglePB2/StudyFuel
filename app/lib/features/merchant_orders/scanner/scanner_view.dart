import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Builds the live camera view; [onCode] gets the raw text of each QR code
/// seen. Injectable so tests and the integration test can fake the camera.
typedef ScannerViewBuilder = Widget Function(
  BuildContext context,
  ValueChanged<String> onCode,
);

final scannerViewBuilderProvider = Provider<ScannerViewBuilder>(
  (ref) =>
      (context, onCode) => CameraScannerView(onCode: onCode),
);

/// Full-area camera preview reading QR codes, with a torch toggle.
class CameraScannerView extends StatefulWidget {
  const CameraScannerView({required this.onCode, super.key});

  final ValueChanged<String> onCode;

  @override
  State<CameraScannerView> createState() => _CameraScannerViewState();
}

class _CameraScannerViewState extends State<CameraScannerView> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final b in capture.barcodes) {
      final text = b.rawValue;
      if (text != null) widget.onCode(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          errorBuilder: (context, error) => const Center(
            child: Padding(
              padding: EdgeInsets.all(SfSpacing.xl),
              child: Text(
                'The camera could not start. Type the code instead.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFFFFFFF)),
              ),
            ),
          ),
        ),
        Positioned(
          top: SfSpacing.sm,
          right: SfSpacing.sm,
          child: ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              final on = state.torchState == TorchState.on;
              return IconButton.filledTonal(
                tooltip: on ? 'Turn torch off' : 'Turn torch on',
                onPressed: _controller.toggleTorch,
                icon: Icon(on ? Icons.flash_on : Icons.flash_off),
              );
            },
          ),
        ),
      ],
    );
  }
}

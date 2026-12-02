import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_orders/scanner/camera_access.dart';
import 'package:studyfuel/features/merchant_orders/scanner/handover_result_sheet.dart';
import 'package:studyfuel/features/merchant_orders/scanner/handover_submit.dart';
import 'package:studyfuel/features/merchant_orders/scanner/pickup_code.dart';
import 'package:studyfuel/features/merchant_orders/scanner/scanner_view.dart';
import 'package:studyfuel/features/merchant_orders/scanner/typed_code_sheet.dart';

/// Where the camera permission stands for this screen.
enum _Camera { checking, needsRationale, denied, permanentlyDenied, granted }

/// Full-screen pickup scanner: reads the student's QR, or takes the six
/// typed characters, and hands the order over. After any result it stops;
/// the cook taps "Scan next".
class MerchantScanScreen extends ConsumerStatefulWidget {
  const MerchantScanScreen({super.key});

  static const notPickupCode = 'Not a StudyFuel pickup code';

  @override
  ConsumerState<MerchantScanScreen> createState() => _MerchantScanScreenState();
}

class _MerchantScanScreenState extends ConsumerState<MerchantScanScreen>
    with WidgetsBindingObserver {
  _Camera _camera = _Camera.checking;

  /// A request is out or its result is on screen: no camera, no new scans.
  bool _stopped = false;

  /// Inline "Not a StudyFuel pickup code"; also the debounce for bad codes.
  String? _badCodeMessage;
  Timer? _badCodeTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_checkCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _badCodeTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system settings screen.
    if (state == AppLifecycleState.resumed && _camera != _Camera.granted) {
      unawaited(_checkCamera());
    }
  }

  _Camera _of(CameraStatus s) => switch (s) {
    CameraStatus.granted => _Camera.granted,
    CameraStatus.denied => _Camera.denied,
    CameraStatus.permanentlyDenied => _Camera.permanentlyDenied,
  };

  Future<void> _checkCamera() async {
    final s = await ref.read(cameraAccessProvider).status();
    if (!mounted) return;
    // "denied" before the first request just means "not asked yet".
    setState(
      () =>
          _camera = s == CameraStatus.denied ? _Camera.needsRationale : _of(s),
    );
  }

  Future<void> _allowCamera() async {
    final s = await ref.read(cameraAccessProvider).request();
    if (mounted) setState(() => _camera = _of(s));
  }

  void _onCode(String raw) {
    if (_stopped) return;
    final token = parsePickupPayload(raw);
    if (token != null) {
      unawaited(_submit(pickupToken: token));
    } else if (_badCodeTimer == null) {
      setState(() => _badCodeMessage = MerchantScanScreen.notPickupCode);
      _badCodeTimer = Timer(const Duration(seconds: 3), () {
        _badCodeTimer = null;
        if (mounted) setState(() => _badCodeMessage = null);
      });
    }
  }

  Future<void> _typeCode() async {
    final code = await showTypedCodeSheet(context);
    if (code != null && mounted) await _submit(code: code);
  }

  /// The one handover path for a scan and a typed code.
  Future<void> _submit({String? pickupToken, String? code}) async {
    if (_stopped) return;
    setState(() => _stopped = true);
    final result = await ref.read(handoverSubmitProvider)(
      pickupToken: pickupToken,
      code: code,
    );
    if (!mounted) return;
    final action = await showHandoverResult(context, result);
    if (!mounted) return;
    switch (action) {
      case ResultAction.retry:
        setState(() => _stopped = false);
        await _submit(pickupToken: pickupToken, code: code);
      case ResultAction.scanNext:
        setState(() => _stopped = false);
      case ResultAction.done:
        context.pop();
      case null:
        break; // Dismissed: stay stopped, "Scan next" is on screen.
    }
  }

  Widget _preview() {
    if (_stopped) {
      return _Panel(
        icon: Icons.qr_code_scanner,
        message: 'Ready for the next order',
        actionLabel: 'Scan next',
        onAction: () => setState(() => _stopped = false),
      );
    }
    return switch (_camera) {
      _Camera.checking => const SizedBox.shrink(),
      _Camera.needsRationale => _Panel(
        icon: Icons.photo_camera_outlined,
        message: 'StudyFuel uses the camera only to scan pickup codes.',
        actionLabel: 'Allow camera',
        onAction: _allowCamera,
      ),
      _Camera.denied => _Panel(
        icon: Icons.no_photography_outlined,
        message:
            'The camera is off, so pickup codes cannot be scanned. You can '
            'still type the code.',
        actionLabel: 'Allow camera',
        onAction: _allowCamera,
      ),
      _Camera.permanentlyDenied => _Panel(
        icon: Icons.no_photography_outlined,
        message:
            'Camera access is blocked. Turn it on in the app settings to '
            'scan, or type the code.',
        actionLabel: 'Open settings',
        onAction: ref.read(cameraAccessProvider).openSettings,
      ),
      _Camera.granted => Stack(
        fit: StackFit.expand,
        children: [
          ref.watch(scannerViewBuilderProvider)(context, _onCode),
          const _Viewfinder(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(SfSpacing.lg),
              child: _Pill(
                _badCodeMessage ?? "Scan the student's pickup QR",
                isAlert: _badCodeMessage != null,
              ),
            ),
          ),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        foregroundColor: const Color(0xFFFFFFFF),
        title: const Text('Scan pickup code'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          Expanded(child: _preview()),
          ColoredBox(
            color: scheme.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: SfButton(
                  label: 'Type code instead',
                  icon: Icons.keyboard_outlined,
                  variant: SfButtonVariant.tonal,
                  fullWidth: true,
                  minHeight: SfSizes.primaryAction,
                  onPressed: _typeCode,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Center(
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          borderRadius: SfRadius.lgAll,
          border: Border.all(color: const Color(0xFFFFFFFF), width: 3),
        ),
      ),
    ),
  );
}

/// White text on a dark scrim (over a live camera picture).
class _Pill extends StatelessWidget {
  const _Pill(this.text, {required this.isAlert});

  final String text;
  final bool isAlert;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xCC000000),
        borderRadius: SfRadius.fullAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SfSpacing.lg,
          vertical: SfSpacing.md,
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: const Color(0xFFFFFFFF),
            fontWeight: isAlert ? FontWeight.w700 : null,
          ),
        ),
      ),
    ),
  );
}

/// Message and one action where the camera would be.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surface,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 64)),
            const SizedBox(height: SfSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: SfSpacing.xl),
            SfButton(label: actionLabel, onPressed: onAction),
          ],
        ),
      ),
    ),
  );
}

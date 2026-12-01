import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Scannable pickup QR: dark modules on a white quiet zone regardless of
/// theme (scanners need it).
class SfQrPanel extends StatelessWidget {
  const SfQrPanel({
    required this.data,
    double maxSize = maxAllowedSize,
    this.semanticLabel = 'Pickup QR code',
    super.key,
  }) : maxSize = maxSize > maxAllowedSize ? maxAllowedSize : maxSize;

  static const double maxAllowedSize = 320;

  final String data;

  /// Upper bound on the square side; values above [maxAllowedSize] are
  /// clamped.
  final double maxSize;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxSize),
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: SfPalette.qrBackground,
              borderRadius: SfRadius.lgAll,
            ),
            child: Padding(
              // Quiet zone.
              padding: const EdgeInsets.all(SfSpacing.xl),
              child: ExcludeSemantics(
                child: QrImageView(
                  data: data,
                  padding: EdgeInsets.zero,
                  backgroundColor: SfPalette.qrBackground,
                  eyeStyle: const QrEyeStyle(color: SfPalette.qrModule),
                  dataModuleStyle: const QrDataModuleStyle(
                    color: SfPalette.qrModule,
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

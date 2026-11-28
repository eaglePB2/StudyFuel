import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Large high-contrast panel for the pickup QR: black modules on a white
/// quiet zone regardless of theme (scanners need it).
///
/// PLACEHOLDER: no QR package is installed yet, so [data] is hashed into a
/// deterministic fake module pattern with real-looking finder squares. It is
/// NOT scannable. Replace [_PlaceholderQrPainter] with a real encoder in P5
/// (SF-P5-ORDR).
class SfQrPanel extends StatelessWidget {
  const SfQrPanel({
    required this.data,
    this.maxSize = 320,
    this.semanticLabel = 'Pickup QR code',
    super.key,
  });

  final String data;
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
                child: CustomPaint(painter: _PlaceholderQrPainter(data)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderQrPainter extends CustomPainter {
  _PlaceholderQrPainter(this.data);

  final String data;
  static const int _n = 25;

  bool _finder(int x, int y) {
    bool inBox(int ox, int oy) =>
        x >= ox && x < ox + 7 && y >= oy && y < oy + 7;
    return inBox(0, 0) || inBox(_n - 7, 0) || inBox(0, _n - 7);
  }

  bool _finderDark(int x, int y) {
    int local(int v) => v < 7 ? v : v - (_n - 7);
    final lx = local(x);
    final ly = local(y);
    final edge = lx == 0 || lx == 6 || ly == 0 || ly == 6;
    final core = lx >= 2 && lx <= 4 && ly >= 2 && ly <= 4;
    return edge || core;
  }

  @override
  void paint(Canvas canvas, Size size) {
    var h = 0x811C9DC5;
    for (final u in data.codeUnits) {
      h = ((h ^ u) * 0x01000193) & 0xFFFFFFFF;
    }
    final cell = size.shortestSide / _n;
    final paint = Paint()..color = SfPalette.qrModule;
    var s = h == 0 ? 1 : h;
    for (var y = 0; y < _n; y++) {
      for (var x = 0; x < _n; x++) {
        s ^= (s << 13) & 0xFFFFFFFF;
        s ^= s >> 17;
        s ^= (s << 5) & 0xFFFFFFFF;
        final dark = _finder(x, y) ? _finderDark(x, y) : (s & 1) == 1;
        if (dark) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PlaceholderQrPainter old) => old.data != data;
}

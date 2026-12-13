import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../support/image_fakes.dart';

Widget _img({
  String? url,
  ImageProvider? provider,
  double size = 80,
  double? width,
  String? label,
}) => SfNetworkImage(
  url: url,
  provider: provider,
  fallbackIcon: Icons.restaurant_menu,
  size: size,
  width: width,
  semanticLabel: label,
);

/// A real [n]x[n] PNG (needs the async zone).
Future<Uint8List> _squarePng(int n) async {
  final rec = ui.PictureRecorder();
  Canvas(rec).drawRect(
    Rect.fromLTWH(0, 0, n.toDouble(), n.toDouble()),
    Paint()..color = const Color(0xFFFF0000),
  );
  final img = await rec.endRecording().toImage(n, n);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

void main() {
  testWidgets('null and empty url show the placeholder, no Image', (t) async {
    await pumpApp(t, _img());
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    await pumpApp(t, _img(url: ''));
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('loading keeps the placeholder in the same slot', (t) async {
    await pumpApp(t, _img(provider: const PendingImage()));
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
    expect(t.getSize(find.byType(SfNetworkImage)), const Size(80, 80));
  });

  testWidgets('loaded shows the image, no placeholder, same size', (t) async {
    await pumpApp(t, _img(provider: pngPhoto));
    await loadPhoto(t);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(SfImagePlaceholder), findsNothing);
    expect(t.getSize(find.byType(SfNetworkImage)), const Size(80, 80));
    expect(t.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
  });

  testWidgets('error falls back to the placeholder', (t) async {
    await pumpApp(t, _img(provider: const BrokenImage()));
    await t.pump();
    await t.pump();
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
  });

  testWidgets('a url that cannot load falls back too (no network)', (t) async {
    await pumpApp(t, _img(url: 'http://127.0.0.1:1/missing.png'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
  });

  testWidgets('decode size is logical size x device pixel ratio', (t) async {
    await pumpApp(t, _img(provider: pngPhoto, size: 56));
    t.view.devicePixelRatio = 3;
    await t.pump();
    final p = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(p.width, 168);
    expect(p.height, 168);
  });

  testWidgets('a square photo in a 2:1 slot decodes square', (t) async {
    final square = await t.runAsync(() => _squarePng(40));
    await pumpApp(
      t,
      _img(provider: MemoryImage(square!), size: 10, width: 20),
      scrollable: false,
    );
    final p = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(p.policy, ResizeImagePolicy.fit);
    final info = await t.runAsync(() async {
      final done = Completer<ImageInfo>();
      p.resolve(ImageConfiguration.empty).addListener(
        ImageStreamListener((i, _) => done.complete(i)),
      );
      return done.future;
    });
    expect(info!.image.width, info.image.height);
    expect(info.image.width, 20); // larger slot side, not stretched to 20x10
  });

  testWidgets('infinite width falls back to the slot height', (t) async {
    await pumpApp(
      t,
      _img(provider: pngPhoto, size: 100, width: double.infinity),
      scrollable: false,
    );
    t.view.devicePixelRatio = 2;
    await t.pump();
    final p = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(p.width, p.height);
    expect(p.policy, ResizeImagePolicy.fit);
  });

  group('semantics', () {
    testWidgets('silent by default', (t) async {
      final handle = t.ensureSemantics();
      await pumpApp(t, _img(provider: pngPhoto));
      await loadPhoto(t);
      expect(find.byType(Image), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
      handle.dispose();
    });

    testWidgets('a label is announced once as an image', (t) async {
      final handle = t.ensureSemantics();
      await pumpApp(t, _img(provider: pngPhoto, label: 'Nasi Lemak photo'));
      await loadPhoto(t);
      expect(find.bySemanticsLabel('Nasi Lemak photo'), findsOneWidget);
      expect(
        t.getSemantics(find.bySemanticsLabel('Nasi Lemak photo')),
        matchesSemantics(label: 'Nasi Lemak photo', isImage: true),
      );
      handle.dispose();
    });
  });
}

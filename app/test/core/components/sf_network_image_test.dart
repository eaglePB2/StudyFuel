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

  testWidgets('infinite width decodes at the laid-out width', (t) async {
    await pumpApp(
      t,
      _img(provider: pngPhoto, size: 100, width: double.infinity),
      scrollable: false,
    );
    t.view.devicePixelRatio = 2;
    await t.pump();
    final p = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(p.width, 360); // 180 logical (360 physical / 2) x 2
    expect(p.height, 200);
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

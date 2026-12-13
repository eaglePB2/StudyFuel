import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 1x1 PNG, so "loaded" needs no network.
final ImageProvider pngPhoto = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  ),
);

/// Never finishes loading.
class PendingImage extends ImageProvider<PendingImage> {
  const PendingImage();

  @override
  Future<PendingImage> obtainKey(ImageConfiguration configuration) =>
      Future.value(this);

  @override
  ImageStreamCompleter loadImage(
    PendingImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

/// Always fails to load.
class BrokenImage extends ImageProvider<BrokenImage> {
  const BrokenImage();

  @override
  Future<BrokenImage> obtainKey(ImageConfiguration configuration) =>
      Future.value(this);

  @override
  ImageStreamCompleter loadImage(
    BrokenImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(Exception('no photo')),
  );
}

/// Decodes [pngPhoto] for real (needs the async zone) and pumps one frame.
Future<void> loadPhoto(WidgetTester t) async {
  await t.runAsync(() async {
    await precacheImage(pngPhoto, t.element(find.byType(Image).first));
  });
  await t.pump();
}

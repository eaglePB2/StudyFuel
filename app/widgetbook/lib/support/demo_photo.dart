import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Offline stand-in for a photo: a 1x1 PNG that `BoxFit.cover` stretches into a
/// flat block, so the loaded state shows without a network.
final ImageProvider demoPhoto = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  ),
);

/// An image that never finishes loading, to show the loading state.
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

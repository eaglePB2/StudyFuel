import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';

/// The app's assets (`assets/brand/...`) reach this catalogue as a dependency, under `packages/studyfuel/`.
/// `SfBrandLogo` asks for the app's own key, so retry under the package prefix.
class PackageAssetBundle extends CachingAssetBundle {
  PackageAssetBundle(this.inner);

  final AssetBundle inner;

  @override
  Future<ByteData> load(String key) async {
    // Package key first: asking for the bare key first makes the web engine log a 404 per logo.
    try {
      return await inner.load('packages/studyfuel/$key');
    } on FlutterError {
      return inner.load(key);
    }
  }
}

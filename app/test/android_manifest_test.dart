import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('main Android manifest declares INTERNET permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('<uses-permission android:name="android.permission.INTERNET"'),
    );
  });

  test('main Android manifest declares CAMERA permission (pickup scanner)', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('<uses-permission android:name="android.permission.CAMERA"'),
    );
    // Phones without a camera can still install it and type codes.
    expect(manifest, contains('android:name="android.hardware.camera"'));
    expect(manifest, contains('android:required="false"'));
  });

  test('main Android manifest opts in to predictive back', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('android:enableOnBackInvokedCallback="true"'),
    );
  });
}

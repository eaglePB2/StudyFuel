import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraStatus { granted, denied, permanentlyDenied }

/// Camera permission, behind an interface so tests need no platform channel.
abstract interface class CameraAccess {
  Future<CameraStatus> status();

  /// Shows the system prompt (if still allowed) and returns the answer.
  Future<CameraStatus> request();

  Future<void> openSettings();
}

class DeviceCameraAccess implements CameraAccess {
  const DeviceCameraAccess();

  static CameraStatus _of(PermissionStatus s) => s.isGranted
      ? CameraStatus.granted
      : (s.isPermanentlyDenied
            ? CameraStatus.permanentlyDenied
            : CameraStatus.denied);

  @override
  Future<CameraStatus> status() async => _of(await Permission.camera.status);

  @override
  Future<CameraStatus> request() async =>
      _of(await Permission.camera.request());

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }
}

final cameraAccessProvider = Provider<CameraAccess>(
  (ref) => const DeviceCameraAccess(),
);

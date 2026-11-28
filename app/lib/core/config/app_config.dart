import 'package:flutter/foundation.dart';

/// Base URL of the Laravel API. 10.0.2.2 is the host machine from the Android
/// emulator. Override with `--dart-define=API_BASE_URL=...`.
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);

/// Shows the dev role picker instead of the login screen. Always on in debug;
/// release builds need `--dart-define=DEV_ROLE_PICKER=true`.
const bool kEnableDevRolePicker =
    kDebugMode || bool.fromEnvironment('DEV_ROLE_PICKER');

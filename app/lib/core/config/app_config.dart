/// Base URL of the Laravel API. 10.0.2.2 is the host machine from the Android
/// emulator. Override with `--dart-define=API_BASE_URL=...`.
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);

/// UTC offset of the campus. Pickup slots are campus wall-clock times, so
/// they render in this offset whatever zone the phone is in. Malaysia has no
/// DST, so a fixed offset is correct. Must match the backend setting
/// `STUDYFUEL_TIMEZONE` (`config/studyfuel.php` `timezone`, default
/// `Asia/Kuala_Lumpur`).
const Duration kCampusUtcOffset = Duration(hours: 8);

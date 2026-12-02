import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';
import 'package:studyfuel/features/profile/data/profile_stats.dart';

/// Order stats for the profile header. Failure is shown quietly (the screen
/// never waits on it), so no hidden retries.
final profileStatsProvider = FutureProvider.autoDispose<ProfileStats>(
  (ref) => ref.watch(profileRepositoryProvider).stats(),
  retry: (_, _) => null,
);

/// Picks a photo; `null` when the user backs out. Overridden in tests.
typedef PickImage = Future<XFile?> Function(ImageSource source);

final imagePickerProvider = Provider<PickImage>(
  (ref) => (source) => ImagePicker().pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
  ),
);

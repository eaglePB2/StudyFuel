import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:studyfuel/features/profile/data/faq.dart';
import 'package:studyfuel/features/profile/data/faq_repository.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';
import 'package:studyfuel/features/profile/data/profile_stats.dart';

/// Order stats for the profile header. Failure is shown quietly (the screen
/// never waits on it), so no hidden retries.
final profileStatsProvider = FutureProvider.autoDispose<ProfileStats>(
  (ref) => ref.watch(profileRepositoryProvider).stats(),
  retry: (_, _) => null,
);

/// The FAQ: the cached copy first (if any), then the fresh one. A failed
/// refresh is only an error when there is nothing cached to show.
final faqProvider = StreamProvider.autoDispose<List<FaqCategory>>((ref) async* {
  final repo = ref.watch(faqRepositoryProvider);
  final cached = repo.cached();
  if (cached != null) yield cached;
  try {
    yield await repo.fetch();
  } on Object {
    if (cached == null) rethrow;
  }
}, retry: (_, _) => null);

/// Picks a photo; `null` when the user backs out. Overridden in tests.
typedef PickImage = Future<XFile?> Function(ImageSource source);

final imagePickerProvider = Provider<PickImage>(
  (ref) => (source) => ImagePicker().pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
  ),
);

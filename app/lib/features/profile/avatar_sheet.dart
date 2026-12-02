import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';
import 'package:studyfuel/features/profile/providers/profile_providers.dart';

Future<void> showAvatarSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const AvatarSheet(),
);

/// Profile photo actions on the shared [SfPhotoSheet].
class AvatarSheet extends ConsumerWidget {
  const AvatarSheet({super.key});

  /// A rejected photo comes back as a field error under `avatar`.
  static String _apiMessage(ApiException e) => e is ApiValidationException
      ? (e.fieldErrors['avatar']?.firstOrNull ?? messageFor(e))
      : messageFor(e);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read from ref before any await: the sheet can be dismissed mid-upload.
    Future<String?> pick(ImageSource source) async {
      final repo = ref.read(profileRepositoryProvider);
      final session = ref.read(sessionProvider.notifier);
      final file = await ref.read(imagePickerProvider)(source);
      if (file == null) return null;
      final user = await repo.uploadAvatar(
        path: file.path,
        filename: file.name,
      );
      session.updateUser(user);
      return 'Photo updated';
    }

    Future<String?> remove() async {
      final session = ref.read(sessionProvider.notifier);
      final user = await ref.read(profileRepositoryProvider).removeAvatar();
      session.updateUser(user);
      return 'Photo removed';
    }

    return SfPhotoSheet(
      hasPhoto: ref.watch(
        sessionProvider.select((s) => s.user?.avatarUrl != null),
      ),
      onPick: pick,
      onRemove: remove,
      apiMessage: _apiMessage,
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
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

/// Photo actions: gallery, camera, remove. Stays open while the upload runs
/// (progress bar, rows disabled); closes with a snackbar on success.
class AvatarSheet extends ConsumerStatefulWidget {
  const AvatarSheet({super.key});

  @override
  ConsumerState<AvatarSheet> createState() => _AvatarSheetState();
}

class _AvatarSheetState extends ConsumerState<AvatarSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final done = await action();
      // Backing out of the picker is not an error: stay as is.
      if (done == null || !mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = _apiMessage(e));
    } on Object {
      if (mounted) setState(() => _error = 'Could not open the photo picker.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A rejected photo comes back as a field error under `avatar`.
  String _apiMessage(ApiException e) => e is ApiValidationException
      ? (e.fieldErrors['avatar']?.firstOrNull ?? messageFor(e))
      : messageFor(e);

  Future<String?> _pick(ImageSource source) async {
    // Read from ref before any await: the sheet can be dismissed mid-upload.
    final repo = ref.read(profileRepositoryProvider);
    final session = ref.read(sessionProvider.notifier);
    final file = await ref.read(imagePickerProvider)(source);
    if (file == null) return null;
    final user = await repo.uploadAvatar(path: file.path, filename: file.name);
    session.updateUser(user);
    return 'Photo updated';
  }

  Future<String> _remove() async {
    final session = ref.read(sessionProvider.notifier);
    final user = await ref.read(profileRepositoryProvider).removeAvatar();
    session.updateUser(user);
    return 'Photo removed';
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = ref.watch(
      sessionProvider.select((s) => s.user?.avatarUrl != null),
    );
    final scheme = Theme.of(context).colorScheme;
    Widget tile(IconData icon, String label, Future<String?> Function() go) =>
        ListTile(
          leading: Icon(icon),
          title: Text(label),
          enabled: !_busy,
          minTileHeight: 56,
          onTap: () => _run(go),
        );
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_busy) const LinearProgressIndicator(),
            tile(Icons.photo_library_outlined, 'Choose from gallery',
                () => _pick(ImageSource.gallery)),
            tile(Icons.photo_camera_outlined, 'Take photo',
                () => _pick(ImageSource.camera)),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline, color: scheme.error),
                title: Text(
                  'Remove photo',
                  style: TextStyle(color: scheme.error),
                ),
                enabled: !_busy,
                minTileHeight: 56,
                onTap: () => _run(_remove),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: SfInlineBanner(message: _error!),
              ),
          ],
        ),
      ),
    );
  }
}

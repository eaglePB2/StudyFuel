import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/sf_inline_banner.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Photo actions: gallery, camera, remove (when [hasPhoto]). Stays open while
/// an action runs (progress bar, rows disabled). An action returns the
/// snackbar text on success, which also closes the sheet; null (the user
/// backed out of the picker) leaves the sheet as it is.
class SfPhotoSheet extends StatefulWidget {
  const SfPhotoSheet({
    required this.hasPhoto,
    required this.onPick,
    required this.onRemove,
    required this.apiMessage,
    super.key,
  });

  final bool hasPhoto;
  final Future<String?> Function(ImageSource source) onPick;
  final Future<String?> Function() onRemove;

  /// Copy for an [ApiException] thrown by an action.
  final String Function(ApiException e) apiMessage;

  @override
  State<SfPhotoSheet> createState() => _SfPhotoSheetState();
}

class _SfPhotoSheetState extends State<SfPhotoSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final done = await action();
      if (done == null || !mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = widget.apiMessage(e));
    } on Object {
      if (mounted) setState(() => _error = 'Could not open the photo picker.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            tile(
              Icons.photo_library_outlined,
              'Choose from gallery',
              () => widget.onPick(ImageSource.gallery),
            ),
            tile(
              Icons.photo_camera_outlined,
              'Take photo',
              () => widget.onPick(ImageSource.camera),
            ),
            if (widget.hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline, color: scheme.error),
                title: Text(
                  'Remove photo',
                  style: TextStyle(color: scheme.error),
                ),
                enabled: !_busy,
                minTileHeight: 56,
                onTap: () => _run(widget.onRemove),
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

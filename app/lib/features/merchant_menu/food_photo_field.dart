import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Square photo preview with a button that opens the photo sheet. Shows the
/// newly picked file ([pickedPath]) over the saved [imageUrl].
class FoodPhotoField extends StatelessWidget {
  const FoodPhotoField({
    required this.pickedPath,
    required this.imageUrl,
    required this.onTap,
    super.key,
  });

  final String? pickedPath;
  final String? imageUrl;
  final VoidCallback onTap;

  static const double _size = 160;

  bool get _hasPhoto => pickedPath != null || imageUrl != null;

  Widget _preview() {
    const placeholder = SfImagePlaceholder(
      icon: Icons.add_a_photo_outlined,
      size: _size,
    );
    final picked = pickedPath;
    final url = imageUrl;
    if (picked != null) {
      return Image.file(
        File(picked),
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    if (url != null) {
      return Image.network(
        url,
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return placeholder;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: InkWell(
            onTap: onTap,
            borderRadius: SfRadius.mdAll,
            child: ClipRRect(borderRadius: SfRadius.mdAll, child: _preview()),
          ),
        ),
        const SizedBox(height: SfSpacing.sm),
        SizedBox(
          width: _size,
          child: SfButton(
            key: const Key('food-photo-button'),
            label: _hasPhoto ? 'Change photo' : 'Add photo',
            icon: Icons.photo_camera_outlined,
            variant: SfButtonVariant.tonal,
            fullWidth: true,
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: SfSpacing.xs),
        Text(
          'Square photos work best',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.sf.textSecondary),
        ),
      ],
    );
  }
}

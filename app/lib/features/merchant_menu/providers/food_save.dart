import 'package:image_picker/image_picker.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_menu_repository.dart';

/// What the form sends. [image] is a newly picked photo; [removeImage] asks
/// to delete the current one (ignored when [image] is set).
class FoodDraft {
  const FoodDraft({
    required this.name,
    required this.description,
    required this.priceSen,
    required this.stock,
    required this.isActive,
    required this.tags,
    this.image,
    this.removeImage = false,
  });

  final String name;
  final String description;
  final int priceSen;
  final int stock;
  final bool isActive;
  final List<String> tags;
  final XFile? image;
  final bool removeImage;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'description': description.trim(),
    'price_sen': priceSen,
    'stock': stock,
    'is_active': isActive,
    'tags': tags,
  };
}

sealed class FoodSaveResult {
  const FoodSaveResult();
}

/// Food and photo (if any) are saved.
final class FoodSaved extends FoodSaveResult {
  const FoodSaved(this.food);

  final PartnerFood food;
}

/// The food is saved (it has an id now) but the photo step failed.
final class FoodSavedNoPhoto extends FoodSaveResult {
  const FoodSavedNoPhoto(this.food, this.error);

  final PartnerFood food;
  final ApiException error;
}

/// Nothing was saved (validation, network, 404...).
final class FoodSaveFailed extends FoodSaveResult {
  const FoodSaveFailed(this.error);

  final ApiException error;
}

/// Creates ([id] null) or patches the food, then uploads or removes the
/// photo. A new food's photo goes up right after the create returns its id.
Future<FoodSaveResult> saveFood(
  PartnerMenuRepository repo, {
  required FoodDraft draft,
  int? id,
  bool hadImage = false,
}) async {
  PartnerFood food;
  try {
    food = id == null
        ? await repo.create(draft.toJson())
        : await repo.update(id, draft.toJson());
  } on Object catch (e) {
    return FoodSaveFailed(ApiException.of(e));
  }
  final image = draft.image;
  try {
    if (image != null) {
      food = await repo.uploadImage(
        food.id,
        path: image.path,
        filename: image.name,
      );
    } else if (draft.removeImage && hadImage) {
      food = await repo.removeImage(food.id);
    }
  } on Object catch (e) {
    return FoodSavedNoPhoto(food, ApiException.of(e));
  }
  return FoodSaved(food);
}

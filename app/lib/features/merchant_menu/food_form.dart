import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/auth/auth_field.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_menu_repository.dart';
import 'package:studyfuel/features/merchant_menu/food_photo_field.dart';
import 'package:studyfuel/features/merchant_menu/food_tag_input.dart';
import 'package:studyfuel/features/merchant_menu/food_validators.dart';
import 'package:studyfuel/features/merchant_menu/money_input.dart';
import 'package:studyfuel/features/merchant_menu/partner_menu_messages.dart';
import 'package:studyfuel/features/merchant_menu/providers/food_save.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';
import 'package:studyfuel/features/merchant_menu/stock_input.dart';

/// The add / edit form for one food ([food] null = add). After a save whose
/// photo step failed, the form stays open on the new food's id so Save
/// retries the photo.
class FoodForm extends ConsumerStatefulWidget {
  const FoodForm({this.food, super.key});

  final PartnerFood? food;

  @override
  ConsumerState<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends ConsumerState<FoodForm> {
  late final AuthField _name;
  late final AuthField _price;
  late final AuthField _stock;
  late final AuthField _desc;
  late bool _active;
  late List<String> _tags;
  late String _baseline;

  /// The food's id once it exists (edit, or after a create).
  int? _id;
  String? _imageUrl;
  String _savedName = '';
  XFile? _picked;
  bool _removePhoto = false;
  Map<int, String> _tagErrors = const {};
  String? _banner;
  bool _saving = false;

  bool get _editing => _id != null;

  /// All edits as one string; the form is dirty when it differs from the
  /// baseline. [photo] false stands in for "no photo change".
  String _sig({bool photo = true}) => [
    _name.text,
    _price.text,
    _stock.text,
    _desc.text,
    _active,
    _tags.join(','),
    if (photo) _picked?.path ?? '' else '',
    if (photo) _removePhoto else false,
  ].join('|');

  bool get _dirty => _sig() != _baseline;

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    final f = widget.food;
    _id = f?.id;
    _imageUrl = f?.imageUrl;
    _savedName = f?.name ?? '';
    _active = f?.isActive ?? true;
    _tags = [...?f?.tags];
    _name = AuthField(
      validator: FoodValidators.name,
      onUpdate: update,
      initial: f?.name ?? '',
    );
    _price = AuthField(
      validator: FoodValidators.price,
      onUpdate: update,
      initial: f == null ? '' : formatSenInput(f.priceSen),
    );
    _stock = AuthField(
      validator: FoodValidators.stock,
      onUpdate: update,
      initial: f == null ? '' : '${f.stock}',
    );
    _desc = AuthField(
      validator: FoodValidators.description,
      onUpdate: update,
      initial: f?.description ?? '',
    );
    _baseline = _sig();
  }

  @override
  void dispose() {
    for (final f in [_name, _price, _stock, _desc]) {
      f.dispose();
    }
    super.dispose();
  }

  void Function(String) _edited(AuthField f) => (v) {
    f.onChanged(v);
    setState(() {});
  };

  bool get _hasPhoto => _picked != null || (_imageUrl != null && !_removePhoto);

  Future<void> _openPhotoSheet() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SfPhotoSheet(
      hasPhoto: _hasPhoto,
      onPick: _pick,
      onRemove: _remove,
      apiMessage: PartnerMenuMessages.messageFor,
    ),
  );

  Future<String?> _pick(ImageSource source) async {
    final file = await ref.read(foodImagePickerProvider)(source);
    if (file == null || !mounted) return null;
    setState(() {
      _picked = file;
      _removePhoto = false;
    });
    return 'Photo selected. Save to upload it.';
  }

  Future<String?> _remove() async {
    setState(() {
      _picked = null;
      _removePhoto = _imageUrl != null;
    });
    return 'Photo will be removed when you save.';
  }

  Future<void> _save() async {
    if (_saving || !validateAll([_name, _price, _stock, _desc])) return;
    setState(() {
      _saving = true;
      _banner = null;
      _tagErrors = const {};
    });
    // Read before the await: the user may leave mid-save.
    final repo = ref.read(partnerMenuRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final menu = ref.read(partnerMenuProvider.notifier);
    final result = await saveFood(
      repo,
      id: _id,
      hadImage: _imageUrl != null,
      draft: FoodDraft(
        name: _name.text,
        description: _desc.text,
        priceSen: parseRmToSen(_price.text)!,
        stock: int.parse(_stock.text.trim()),
        isActive: _active,
        tags: _tags,
        image: _picked,
        removeImage: _removePhoto,
      ),
    );
    // The user may have left mid-save: the list still has to show the food.
    if (result is! FoodSaveFailed) unawaited(menu.refresh());
    if (!mounted) return;
    switch (result) {
      case FoodSaved():
        messenger.showSnackBar(const SnackBar(content: Text('Food saved')));
        context.pop();
      case FoodSavedNoPhoto(:final food, :final error):
        setState(() {
          _saving = false;
          _id = food.id;
          _imageUrl = food.imageUrl;
          _savedName = food.name;
          _baseline = _sig(photo: false);
          _banner = _photoFailure(error);
        });
      case FoodSaveFailed(:final error):
        setState(() => _saving = false);
        _showErrors(error);
    }
  }

  String _photoFailure(ApiException e) {
    final reason = e is ApiValidationException
        ? e.fieldErrors['image']?.firstOrNull
        : null;
    return reason == null
        ? PartnerMenuMessages.photoNotUploaded
        : '${PartnerMenuMessages.photoNotUploaded}: $reason';
  }

  /// 422 field errors go under their fields (`tags.N` on chip N); anything
  /// else becomes the banner.
  void _showErrors(ApiException e) {
    final fields = e is ApiValidationException
        ? e.fieldErrors
        : const <String, List<String>>{};
    final byKey = {
      'name': _name,
      'price_sen': _price,
      'stock': _stock,
      'description': _desc,
    };
    String? banner = fields.isEmpty ? PartnerMenuMessages.messageFor(e) : null;
    final tagErrors = <int, String>{};
    for (final entry in fields.entries) {
      final message = entry.value.firstOrNull ?? e.message;
      if (entry.key == 'tags' || entry.key.startsWith('tags.')) {
        final i = entry.key == 'tags'
            ? null
            : int.tryParse(entry.key.substring(5));
        tagErrors[i ?? -1] = message;
      } else if (byKey[entry.key] case final field?) {
        field.setServerError(message);
      } else {
        banner ??= message;
      }
    }
    for (final f in byKey.values) {
      if (f.error != null) {
        f.focusNode.requestFocus();
        break;
      }
    }
    setState(() {
      _tagErrors = tagErrors;
      _banner = banner;
    });
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    Key? actionKey,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              key: actionKey,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _delete() async {
    final ok = await _confirm(
      title: "Delete '$_savedName'?",
      message: "Past orders keep it. This can't be undone.",
      action: 'Delete',
      actionKey: const Key('food-delete-confirm'),
    );
    if (!ok || !mounted) return;
    setState(() {
      _saving = true;
      _banner = null;
    });
    final repo = ref.read(partnerMenuRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final menu = ref.read(partnerMenuProvider.notifier);
    final id = _id!;
    final name = _savedName;
    try {
      await repo.delete(id);
      unawaited(menu.refresh());
      messenger.showSnackBar(SnackBar(content: Text("Deleted '$name'")));
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _banner = PartnerMenuMessages.messageFor(e);
      });
    }
  }

  Future<void> _onPop() async {
    final discard = await _confirm(
      title: 'Discard changes?',
      message: 'Your changes have not been saved.',
      action: 'Discard',
      actionKey: const Key('food-discard-confirm'),
    );
    if (discard && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onPop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_editing ? 'Edit food' : 'Add food')),
        bottomNavigationBar: SfBottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (banner != null) ...[
                SfInlineBanner(message: banner),
                const SizedBox(height: SfSpacing.md),
              ],
              SfButton(
                key: const Key('food-save'),
                label: 'Save',
                fullWidth: true,
                minHeight: SfSizes.primaryAction,
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(SfSpacing.xl),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: SfSizes.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.food?.adminHidden case final hidden?) ...[
                      SfInlineBanner(
                        message: PartnerMenuMessages.hiddenNotice(
                          hidden.reason,
                        ),
                        variant: SfBannerVariant.warning,
                      ),
                      const SizedBox(height: SfSpacing.lg),
                    ],
                    FoodPhotoField(
                      pickedPath: _picked?.path,
                      imageUrl: _removePhoto ? null : _imageUrl,
                      onTap: _openPhotoSheet,
                    ),
                    const SizedBox(height: SfSpacing.lg),
                    SfTextField(
                      key: const Key('food-name'),
                      label: 'Name',
                      controller: _name.controller,
                      focusNode: _name.focusNode,
                      errorText: _name.error,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: _edited(_name),
                    ),
                    const SizedBox(height: SfSpacing.lg),
                    SfTextField(
                      key: const Key('food-price'),
                      label: 'Price',
                      prefixText: 'RM ',
                      hintText: '8.50',
                      controller: _price.controller,
                      focusNode: _price.focusNode,
                      errorText: _price.error,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      textInputAction: TextInputAction.next,
                      onChanged: _edited(_price),
                    ),
                    const SizedBox(height: SfSpacing.lg),
                    StockInput(
                      key: const Key('food-stock'),
                      controller: _stock.controller,
                      focusNode: _stock.focusNode,
                      errorText: _stock.error,
                      itemLabel: _name.text.trim().isEmpty
                          ? 'this food'
                          : _name.text.trim(),
                      onChanged: () => _edited(_stock)(_stock.text),
                    ),
                    const SizedBox(height: SfSpacing.sm),
                    SwitchListTile(
                      key: const Key('food-active'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show on menu'),
                      subtitle: Text(
                        widget.food?.adminHidden == null
                            ? 'Off keeps it as a draft'
                            : PartnerMenuMessages.hiddenSwitchHelp,
                      ),
                      value: _active,
                      onChanged: (v) => setState(() => _active = v),
                    ),
                    const SizedBox(height: SfSpacing.sm),
                    FoodTagInput(
                      tags: _tags,
                      errors: _tagErrors,
                      onChanged: (t) => setState(() {
                        _tags = t;
                        _tagErrors = const {};
                      }),
                    ),
                    const SizedBox(height: SfSpacing.lg),
                    SfTextField(
                      key: const Key('food-description'),
                      label: 'Description (optional)',
                      controller: _desc.controller,
                      focusNode: _desc.focusNode,
                      errorText: _desc.error,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: _edited(_desc),
                    ),
                    if (_editing) ...[
                      const SizedBox(height: SfSpacing.xxl),
                      SfButton(
                        key: const Key('food-delete'),
                        label: 'Delete food',
                        icon: Icons.delete_outline,
                        variant: SfButtonVariant.text,
                        onPressed: _saving ? null : _delete,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/auth/auth_field.dart';
import 'package:studyfuel/features/merchant_menu/food_photo_field.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';
import 'package:studyfuel/features/merchant_store/hours_draft.dart';
import 'package:studyfuel/features/merchant_store/partner_store_messages.dart';
import 'package:studyfuel/features/merchant_store/pause_card.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';
import 'package:studyfuel/features/merchant_store/store_validators.dart';

/// The Store tab once the store is loaded. [initial] fills the fields once;
/// later store changes (pause, photo, hours) do not touch what is typed. The
/// tab stays alive in the shell, so a half-edited form survives a tab switch
/// and there is no discard prompt on Back.
class StoreForm extends ConsumerStatefulWidget {
  const StoreForm({required this.initial, super.key});

  final PartnerStore initial;

  @override
  ConsumerState<StoreForm> createState() => _StoreFormState();
}

class _StoreFormState extends ConsumerState<StoreForm> {
  late final AuthField _name;
  late final AuthField _desc;
  late final AuthField _address;
  late final AuthField _phone;
  late final AuthField _email;
  late final AuthField _capacity;
  late String _baseline;
  String? _banner;
  bool _saving = false;

  List<AuthField> get _fields => [
    _name,
    _desc,
    _address,
    _phone,
    _email,
    _capacity,
  ];

  String get _sig => _fields.map((f) => f.text).join('|');

  bool get _dirty => _sig != _baseline;

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    final s = widget.initial;
    AuthField field(String? Function(String) v, String? initial) =>
        AuthField(validator: v, onUpdate: update, initial: initial ?? '');
    _name = field(StoreValidators.name, s.name);
    _desc = field(StoreValidators.description, s.description);
    _address = field(StoreValidators.address, s.address);
    _phone = field(StoreValidators.phone, s.phone);
    _email = field(StoreValidators.email, s.email);
    _capacity = field(StoreValidators.slotCapacity, s.slotCapacity.toString());
    _baseline = _sig;
  }

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  void Function(String) _edited(AuthField f) => (v) {
    f.onChanged(v);
    setState(() {});
  };

  PartnerStoreNotifier get _store => ref.read(partnerStoreProvider.notifier);

  /// Trimmed, and empty becomes null, as the server stores it.
  static String? _opt(AuthField f) {
    final t = f.text.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _save() async {
    if (_saving || !validateAll(_fields)) return;
    setState(() {
      _saving = true;
      _banner = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _store.saveProfile({
        'name': _name.text.trim(),
        'description': _opt(_desc),
        'address': _opt(_address),
        'phone': _opt(_phone),
        'email': _opt(_email),
        'slot_capacity': int.parse(_capacity.text.trim()),
      });
      messenger.showSnackBar(
        const SnackBar(content: Text('Store details saved')),
      );
      if (mounted) {
        setState(() {
          _saving = false;
          _baseline = _sig;
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showErrors(e);
    }
  }

  /// 422 field errors go under their fields; anything else is the banner.
  void _showErrors(ApiException e) {
    final banner = e is ApiValidationException && e.fieldErrors.isNotEmpty
        ? applyApiError(
            e,
            byKey: {
              'name': _name,
              'description': _desc,
              'address': _address,
              'phone': _phone,
              'email': _email,
              'slot_capacity': _capacity,
            },
            order: _fields,
          )
        : PartnerStoreMessages.messageFor(e);
    setState(() => _banner = banner);
  }

  Future<void> _openPhotoSheet() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SfPhotoSheet(
      hasPhoto: ref.read(partnerStoreProvider).store?.imageUrl != null,
      onPick: _pick,
      onRemove: _remove,
      apiMessage: PartnerStoreMessages.messageFor,
    ),
  );

  /// The photo goes up at once (the sheet shows the progress); the server
  /// crops it.
  Future<String?> _pick(ImageSource source) async {
    final file = await ref.read(foodImagePickerProvider)(source);
    if (file == null) return null;
    await _store.uploadImage(path: file.path, filename: file.name);
    return 'Photo updated';
  }

  Future<String?> _remove() async {
    await _store.removeImage();
    return 'Photo removed';
  }

  @override
  Widget build(BuildContext context) {
    final store =
        ref.watch(partnerStoreProvider.select((s) => s.store)) ??
        widget.initial;
    final banner = _banner;
    return Scaffold(
      appBar: AppBar(title: const Text('Store')),
      bottomNavigationBar: SfBottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (banner != null) ...[
              SfInlineBanner(message: banner),
              const SizedBox(height: SfSpacing.md),
            ],
            SfButton(
              key: const Key('store-save'),
              label: 'Save',
              fullWidth: true,
              minHeight: SfSizes.primaryAction,
              isLoading: _saving,
              onPressed: _dirty ? _save : null,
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
                  if (!store.isActive || store.adminHidden != null) ...[
                    SfInlineBanner(
                      message: PartnerStoreMessages.hiddenBanner(
                        store.adminHidden?.reason ?? '',
                      ),
                      variant: SfBannerVariant.warning,
                    ),
                    const SizedBox(height: SfSpacing.lg),
                  ],
                  const PauseCard(),
                  const SizedBox(height: SfSpacing.lg),
                  FoodPhotoField(
                    pickedPath: null,
                    imageUrl: store.imageUrl,
                    onTap: _openPhotoSheet,
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfTextField(
                    key: const Key('store-name'),
                    label: 'Name',
                    controller: _name.controller,
                    focusNode: _name.focusNode,
                    errorText: _name.error,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: _edited(_name),
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfTextField(
                    key: const Key('store-description'),
                    label: 'Description (optional)',
                    controller: _desc.controller,
                    focusNode: _desc.focusNode,
                    errorText: _desc.error,
                    helperText: '${_desc.text.trim().length}/500',
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: _edited(_desc),
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfTextField(
                    key: const Key('store-address'),
                    label: 'Address (optional)',
                    controller: _address.controller,
                    focusNode: _address.focusNode,
                    errorText: _address.error,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onChanged: _edited(_address),
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfTextField(
                    key: const Key('store-phone'),
                    label: 'Phone (optional)',
                    controller: _phone.controller,
                    focusNode: _phone.focusNode,
                    errorText: _phone.error,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onChanged: _edited(_phone),
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfTextField(
                    key: const Key('store-email'),
                    label: 'Email (optional)',
                    controller: _email.controller,
                    focusNode: _email.focusNode,
                    errorText: _email.error,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: _edited(_email),
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfTextField(
                    key: const Key('store-slot-capacity'),
                    label: 'Orders per pickup time',
                    controller: _capacity.controller,
                    focusNode: _capacity.focusNode,
                    errorText: _capacity.error,
                    helperText: 'Orders one pickup time can take',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: _edited(_capacity),
                  ),
                  const SizedBox(height: SfSpacing.lg),
                  SfListRow(
                    key: const Key('store-hours-row'),
                    icon: Icons.schedule,
                    label: 'Opening hours',
                    value: hoursSummary(store.hours),
                    onTap: () => context.push(Routes.merchantStoreHours),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

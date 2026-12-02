import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/auth_banner.dart';
import 'package:studyfuel/features/auth/auth_field.dart';
import 'package:studyfuel/features/auth/auth_validators.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';

/// Name and phone. Email is shown read-only (it is the login).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final AuthField _name;
  late final AuthField _phone;
  late final TextEditingController _email;
  AuthBanner? _banner;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    final user = ref.read(sessionProvider).user;
    _name = AuthField(
      validator: AuthValidators.name,
      onUpdate: update,
      initial: user?.name ?? '',
    );
    // Phone is optional here: empty clears it.
    _phone = AuthField(
      validator: (v) => v.trim().isEmpty ? null : AuthValidators.phone(v),
      onUpdate: update,
      initial: user?.phone ?? '',
    );
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading || !validateAll([_name, _phone])) return;
    setState(() {
      _loading = true;
      _banner = null;
    });
    final phone = _phone.text.trim();
    // Read from ref before the await: the user may leave mid-save.
    final session = ref.read(sessionProvider.notifier);
    try {
      final user = await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            name: _name.text.trim(),
            phone: phone.isEmpty ? null : AuthValidators.normalizePhone(phone),
          );
      session.updateUser(user);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile saved')));
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      final message = applyApiError(
        e,
        byKey: {'name': _name, 'phone': _phone},
        order: [_name, _phone],
      );
      setState(() => _banner = message == null ? null : errorBanner(message));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SfFormScaffold(
      title: 'Edit profile',
      showBack: true,
      showWordmark: false,
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Save',
          fullWidth: true,
          isLoading: _loading,
          onPressed: _save,
        ),
      ],
      children: [
        SfTextField(
          label: 'Name',
          labelPosition: SfLabelPosition.above,
          controller: _name.controller,
          focusNode: _name.focusNode,
          errorText: _name.error,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onChanged: _name.onChanged,
          onSubmitted: (_) => _phone.focusNode.requestFocus(),
        ),
        SfTextField(
          label: 'Phone',
          labelPosition: SfLabelPosition.above,
          helperText: 'Optional. Leave empty to remove it.',
          controller: _phone.controller,
          focusNode: _phone.focusNode,
          errorText: _phone.error,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: _phone.onChanged,
          onSubmitted: (_) => _save(),
        ),
        SfTextField(
          label: 'Email',
          labelPosition: SfLabelPosition.above,
          helperText: "Email can't be changed here.",
          controller: _email,
          enabled: false,
        ),
      ],
    );
  }
}

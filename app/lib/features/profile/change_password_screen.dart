import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/auth_banner.dart';
import 'package:studyfuel/features/auth/auth_field.dart';
import 'package:studyfuel/features/auth/auth_validators.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';

/// Change the password. The server signs the other devices out; this one
/// stays signed in.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  static const doneMessage =
      'Password changed. Your other devices were signed out.';

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  late final AuthField _current;
  late final AuthField _password;
  late final AuthField _confirm;
  AuthBanner? _banner;
  bool _loading = false;

  List<AuthField> get _all => [_current, _password, _confirm];

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    _current = AuthField(
      validator: AuthValidators.passwordRequired,
      onUpdate: update,
    );
    _password = AuthField(
      validator: AuthValidators.newPassword,
      onUpdate: update,
    );
    _confirm = AuthField(
      validator: AuthValidators.confirm(() => _password.text),
      onUpdate: update,
    );
  }

  @override
  void dispose() {
    for (final f in _all) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !validateAll(_all)) return;
    setState(() {
      _loading = true;
      _banner = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .changePassword(
            currentPassword: _current.text,
            password: _password.text,
            passwordConfirmation: _confirm.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(ChangePasswordScreen.doneMessage)),
      );
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      final message = applyApiError(
        e,
        byKey: {
          'current_password': _current,
          'password': _password,
          'password_confirmation': _confirm,
        },
        order: _all,
      );
      setState(() => _banner = message == null ? null : errorBanner(message));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SfFormScaffold(
      title: 'Change password',
      showBack: true,
      showWordmark: false,
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Change password',
          fullWidth: true,
          isLoading: _loading,
          onPressed: _submit,
        ),
      ],
      children: [
        SfTextField(
          label: 'Current password',
          labelPosition: SfLabelPosition.above,
          controller: _current.controller,
          focusNode: _current.focusNode,
          errorText: _current.error,
          obscureToggle: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.password],
          onChanged: _current.onChanged,
          onSubmitted: (_) => _password.focusNode.requestFocus(),
        ),
        SfTextField(
          label: 'New password',
          labelPosition: SfLabelPosition.above,
          helperText: '8+ characters, a letter and a number',
          controller: _password.controller,
          focusNode: _password.focusNode,
          errorText: _password.error,
          obscureToggle: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: (v) {
            _password.onChanged(v);
            _confirm.onChanged(v);
          },
          onSubmitted: (_) => _confirm.focusNode.requestFocus(),
        ),
        SfTextField(
          label: 'Confirm new password',
          labelPosition: SfLabelPosition.above,
          controller: _confirm.controller,
          focusNode: _confirm.focusNode,
          errorText: _confirm.error,
          obscureToggle: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: _confirm.onChanged,
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}

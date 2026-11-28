import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_banner.dart';
import 'package:studyfuel/features/auth/auth_field.dart';
import 'package:studyfuel/features/auth/auth_validators.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';

/// Student self-registration. On success the session becomes signed in and
/// unverified, so the router sends the user to the verify screen itself.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  late final AuthField _name;
  late final AuthField _email;
  late final AuthField _phone;
  late final AuthField _password;
  late final AuthField _confirm;
  AuthBanner? _banner;
  bool _loading = false;

  List<AuthField> get _all => [_name, _email, _phone, _password, _confirm];

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    _name = AuthField(validator: AuthValidators.name, onUpdate: update);
    _email = AuthField(validator: AuthValidators.email, onUpdate: update);
    _phone = AuthField(validator: AuthValidators.phone, onUpdate: update);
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
    if (_loading) return;
    if (!validateAll(_all)) {
      setState(() => _banner = null);
      return;
    }
    setState(() {
      _loading = true;
      _banner = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: AuthValidators.normalizePhone(_phone.text),
            password: _password.text,
            passwordConfirmation: _confirm.text,
          );
    } on ApiException catch (e) {
      final message = applyApiError(
        e,
        byKey: {
          'name': _name,
          'email': _email,
          'phone': _phone,
          'password': _password,
          'password_confirmation': _confirm,
        },
        order: _all,
      );
      if (mounted) {
        setState(() => _banner = message == null ? null : errorBanner(message));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _next(AuthField field) => field.focusNode.requestFocus();

  @override
  Widget build(BuildContext context) {
    return SfFormScaffold(
      title: 'Create your account',
      subtitle:
          'Use your university email. We will send you a code to '
          'confirm it.',
      showBack: true,
      showWordmark: false,
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Create account',
          fullWidth: true,
          isLoading: _loading,
          onPressed: _submit,
        ),
        SfButton(
          label: 'I already have an account',
          variant: SfButtonVariant.text,
          fullWidth: true,
          onPressed: _loading ? null : () => context.go(Routes.login),
        ),
      ],
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfTextField(
                label: 'Full name',
                labelPosition: SfLabelPosition.above,
                controller: _name.controller,
                focusNode: _name.focusNode,
                errorText: _name.error,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onChanged: _name.onChanged,
                onSubmitted: (_) => _next(_email),
              ),
              const SizedBox(height: 16),
              SfTextField(
                label: 'University email',
                labelPosition: SfLabelPosition.above,
                hintText: 'you@your-university.edu',
                controller: _email.controller,
                focusNode: _email.focusNode,
                errorText: _email.error,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onChanged: _email.onChanged,
                onSubmitted: (_) => _next(_phone),
              ),
              const SizedBox(height: 16),
              SfTextField(
                label: 'Phone number',
                labelPosition: SfLabelPosition.above,
                helperText: '01X-XXX XXXX',
                controller: _phone.controller,
                focusNode: _phone.focusNode,
                errorText: _phone.error,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumber],
                onChanged: _phone.onChanged,
                onSubmitted: (_) => _next(_password),
              ),
              const SizedBox(height: 16),
              SfTextField(
                label: 'Password',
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
                onSubmitted: (_) => _next(_confirm),
              ),
              const SizedBox(height: 16),
              SfTextField(
                label: 'Confirm password',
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
          ),
        ),
      ],
    );
  }
}

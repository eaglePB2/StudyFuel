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

/// Enter the emailed code and a new password. On success the user goes to
/// login with a confirmation (the server has revoked every token).
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    this.email = '',
    this.codeRequested = false,
    super.key,
  });

  /// Carried over from the forgot screen (not a secret).
  final String email;

  /// Arrived from "Send code": show the neutral "if an account exists" note.
  final bool codeRequested;

  /// Same note whether or not the account exists.
  static const sentNotice =
      'If an account exists, we sent a code to your '
      'email.';

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final AuthField _email;
  late final AuthField _code;
  late final AuthField _password;
  late final AuthField _confirm;
  AuthBanner? _banner;
  bool _loading = false;

  List<AuthField> get _all => [_email, _code, _password, _confirm];

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    _email = AuthField(
      validator: AuthValidators.email,
      onUpdate: update,
      initial: widget.email,
    );
    _code = AuthField(validator: AuthValidators.code, onUpdate: update);
    _password = AuthField(
      validator: AuthValidators.newPassword,
      onUpdate: update,
    );
    _confirm = AuthField(
      validator: AuthValidators.confirm(() => _password.text),
      onUpdate: update,
    );
    if (widget.codeRequested) {
      _banner = infoBanner(ResetPasswordScreen.sentNotice);
    }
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
    if (!validateAll(_all)) return;
    setState(() {
      _loading = true;
      _banner = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .resetPassword(
            email: _email.text.trim(),
            code: _code.text,
            password: _password.text,
            passwordConfirmation: _confirm.text,
          );
      if (mounted) {
        context.go(
          Uri(path: Routes.login, queryParameters: {'reset': '1'}).toString(),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      // Contract: every reset failure is `invalid_code` (wrong, expired,
      // burned or unknown account), so one message covers all of them.
      if (e.code == 'invalid_code') {
        _code.setServerError(
          'That code is wrong or has expired. Request a new one.',
        );
        _code.focusNode.requestFocus();
        setState(() {});
        return;
      }
      final message = applyApiError(
        e,
        byKey: {
          'email': _email,
          'code': _code,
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

  void _next(AuthField field) => field.focusNode.requestFocus();

  @override
  Widget build(BuildContext context) {
    return SfFormScaffold(
      title: 'Choose a new password',
      showBack: true,
      showWordmark: false,
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Reset password',
          fullWidth: true,
          isLoading: _loading,
          onPressed: _submit,
        ),
      ],
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfTextField(
                label: 'Email',
                labelPosition: SfLabelPosition.above,
                controller: _email.controller,
                focusNode: _email.focusNode,
                errorText: _email.error,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onChanged: _email.onChanged,
                onSubmitted: (_) => _next(_code),
              ),
              const SizedBox(height: 16),
              Text(
                'Code from your email',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              SfCodeInput(
                controller: _code.controller,
                focusNode: _code.focusNode,
                errorText: _code.error,
                semanticLabel: 'Code from your email',
                textInputAction: TextInputAction.next,
                onChanged: _code.onChanged,
                onCompleted: (_) => _next(_password),
              ),
              const SizedBox(height: 16),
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
                onSubmitted: (_) => _next(_confirm),
              ),
              const SizedBox(height: 16),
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
          ),
        ),
      ],
    );
  }
}

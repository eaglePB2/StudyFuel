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

/// Email and password login. On success the router moves on by itself (it
/// reacts to the session change).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.passwordUpdated = false, super.key});

  /// Arrived from a finished password reset: show a confirmation.
  final bool passwordUpdated;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final AuthField _email;
  late final AuthField _password;
  AuthBanner? _banner;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    void update() {
      if (mounted) setState(() {});
    }

    _email = AuthField(validator: AuthValidators.email, onUpdate: update);
    _password = AuthField(
      validator: AuthValidators.passwordRequired,
      onUpdate: update,
    );
    if (widget.passwordUpdated) {
      _banner = successBanner('Password updated. Log in.');
    }
    // One-shot notice (deactivated account). Cleared after the first frame
    // because providers must not change while the tree builds.
    final notice = ref.read(sessionNoticeProvider);
    if (notice != null) {
      _banner = errorBanner(notice);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(sessionNoticeProvider.notifier).clear();
      });
    }
  }

  // go_router reuses this state when reset navigates to /login?reset=1 while
  // Login is already in the stack, so initState alone misses the flag.
  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.passwordUpdated && !oldWidget.passwordUpdated) {
      _banner = successBanner('Password updated. Log in.');
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!validateAll([_email, _password])) {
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
          .login(email: _email.text.trim(), password: _password.text);
    } on ApiException catch (e) {
      final message = applyApiError(
        e,
        byKey: {'email': _email, 'password': _password},
        order: [_email, _password],
      );
      if (mounted) {
        setState(() => _banner = message == null ? null : errorBanner(message));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SfFormScaffold(
      title: 'Welcome back',
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Log in',
          fullWidth: true,
          isLoading: _loading,
          onPressed: _submit,
        ),
        SfButton(
          label: 'Create account',
          variant: SfButtonVariant.outlined,
          fullWidth: true,
          onPressed: _loading ? null : () => context.push(Routes.register),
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
                onSubmitted: (_) => _password.focusNode.requestFocus(),
              ),
              const SizedBox(height: 16),
              SfTextField(
                label: 'Password',
                labelPosition: SfLabelPosition.above,
                controller: _password.controller,
                focusNode: _password.focusNode,
                errorText: _password.error,
                obscureToggle: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onChanged: _password.onChanged,
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _loading
                      ? null
                      : () => context.push(Routes.forgot),
                  child: const Text('Forgot password?'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

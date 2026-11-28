import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_banner.dart';
import 'package:studyfuel/features/auth/auth_field.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/auth_validators.dart';
import 'package:studyfuel/features/auth/data/auth_repository.dart';

/// Asks for the email and requests a reset code. The result is the same
/// whether or not an account exists (no account enumeration): the user always
/// moves on to the reset screen. Only a rate limit, or no connection at all
/// (nothing was sent, so nothing leaks), is shown as an error.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final AuthField _email;
  AuthBanner? _banner;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _email = AuthField(
      validator: AuthValidators.email,
      onUpdate: () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!validateAll([_email])) {
      setState(() => _banner = null);
      return;
    }
    final email = _email.text.trim();
    setState(() {
      _loading = true;
      _banner = null;
    });
    var proceed = true;
    try {
      await ref.read(authRepositoryProvider).forgotPassword(email);
    } on ApiException catch (e) {
      if (e is ApiThrottledException ||
          e.code == 'throttled' ||
          e is ApiNetworkException) {
        proceed = false;
        if (mounted) setState(() => _banner = errorBanner(messageFor(e)));
      }
      // Any other outcome looks exactly like success.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (proceed && mounted) {
      unawaited(
        context.push(
          Uri(
            path: Routes.reset,
            queryParameters: {'email': email, 'sent': '1'},
          ).toString(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SfFormScaffold(
      title: 'Reset your password',
      subtitle:
          'Enter your email. If an account exists, we will send you a '
          'code.',
      showBack: true,
      showWordmark: false,
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Send code',
          fullWidth: true,
          isLoading: _loading,
          onPressed: _submit,
        ),
      ],
      children: [
        SfTextField(
          label: 'Email',
          labelPosition: SfLabelPosition.above,
          controller: _email.controller,
          focusNode: _email.focusNode,
          errorText: _email.error,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onChanged: _email.onChanged,
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}

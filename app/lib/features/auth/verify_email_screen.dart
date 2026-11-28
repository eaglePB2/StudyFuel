import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/auth_banner.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';

/// Enter the 6-digit code emailed at registration. Verifying updates the
/// session and the router leaves this screen by itself.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  /// Seconds before "Resend code" works again.
  static const resendCooldown = 60;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  Timer? _ticker;
  int _secondsLeft = VerifyEmailScreen.resendCooldown;
  AuthBanner? _banner;
  bool _codeError = false;
  bool _verifying = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _startCountdown(VerifyEmailScreen.resendCooldown);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _ticker?.cancel();
    _secondsLeft = seconds;
    if (seconds <= 0) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsLeft = _secondsLeft - 1);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _verify(String code) async {
    if (_verifying) return;
    if (code.length != 6) {
      setState(() {
        _codeError = true;
        _banner = errorBanner('Enter the 6-digit code.');
      });
      _codeFocus.requestFocus();
      return;
    }
    setState(() {
      _verifying = true;
      _banner = null;
      _codeError = false;
    });
    try {
      await ref.read(sessionProvider.notifier).verifyEmail(code);
    } on ApiException catch (e) {
      if (!mounted) return;
      final isCodeProblem = const {
        'invalid_code',
        'code_expired',
        'too_many_attempts',
      }.contains(e.code);
      if (isCodeProblem) _code.clear();
      setState(() {
        _codeError = isCodeProblem;
        _banner = errorBanner(messageFor(e));
      });
      if (e.code == 'throttled' && e.retryAfter != null) {
        _startCountdown(e.retryAfter!);
      }
      if (isCodeProblem) _codeFocus.requestFocus();
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_resending || _secondsLeft > 0) return;
    setState(() {
      _resending = true;
      _banner = null;
    });
    try {
      await ref.read(sessionProvider.notifier).resendCode();
      if (!mounted) return;
      _code.clear();
      setState(() {
        _codeError = false;
        _banner = successBanner('We sent you a new code.');
      });
      _startCountdown(VerifyEmailScreen.resendCooldown);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _banner = errorBanner(messageFor(e)));
      if (e.code == 'throttled') {
        _startCountdown(e.retryAfter ?? VerifyEmailScreen.resendCooldown);
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(sessionProvider).user?.email;
    final canResend = _secondsLeft <= 0 && !_resending;
    return SfFormScaffold(
      title: 'Check your email',
      subtitle: email == null
          ? 'Enter the 6-digit code we sent you.'
          : 'Enter the 6-digit code we sent to $email.',
      banner: bannerWidget(_banner),
      actions: [
        SfButton(
          label: 'Verify',
          fullWidth: true,
          isLoading: _verifying,
          onPressed: () => _verify(_code.text),
        ),
        SfButton(
          label: _secondsLeft > 0 ? 'Resend in $_secondsLeft s' : 'Resend code',
          variant: SfButtonVariant.outlined,
          fullWidth: true,
          isLoading: _resending,
          onPressed: canResend || _resending ? _resend : null,
        ),
        SfButton(
          label: 'Log out / use another account',
          variant: SfButtonVariant.text,
          fullWidth: true,
          onPressed: () => ref.read(sessionProvider.notifier).logout(),
        ),
      ],
      children: [
        SfCodeInput(
          controller: _code,
          focusNode: _codeFocus,
          autofocus: true,
          isError: _codeError,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_codeError) setState(() => _codeError = false);
          },
          onCompleted: _verify,
        ),
      ],
    );
  }
}

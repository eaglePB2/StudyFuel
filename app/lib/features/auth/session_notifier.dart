import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/data/auth_repository.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/session_state.dart';

/// Owns the signed-in user and the stored token.
///
/// Action methods (login, register, verifyEmail, resendCode, resetPassword)
/// throw [ApiException] so the screen can show a message; they never leave the
/// session half-changed.
class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    // Not inside build: state may not be set while building.
    unawaited(Future<void>.microtask(start));
    return const SessionLoading();
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  /// Restores the session from the stored token. Also the "Retry" action after
  /// a [SessionStartupError].
  Future<void> start() async {
    state = const SessionLoading();
    try {
      final token = await ref.read(tokenStoreProvider).read();
      if (token == null || token.isEmpty) {
        state = const SessionSignedOut();
        return;
      }
      state = SessionSignedIn(await _repo.me());
    } on ApiException catch (e) {
      if (endsSession(e)) {
        await handleUnauthorized(e);
      } else {
        // Offline or server down: keep the token, do not log out.
        state = SessionStartupError(e);
      }
    } on Object {
      // Never leave startup hanging on the splash.
      state = const SessionStartupError(ApiUnknownException());
    }
  }

  Future<void> login({required String email, required String password}) async {
    final result = await _repo.login(email: email, password: password);
    await _signIn(result);
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await _repo.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await _signIn(result);
  }

  Future<void> verifyEmail(String code) async {
    final User user = await _repo.verifyEmail(code);
    state = SessionSignedIn(user);
  }

  /// Replaces the signed-in user with a fresher copy from the API (profile
  /// edits, photo). No-op when nobody is signed in.
  void updateUser(User user) {
    if (state is SessionSignedIn) state = SessionSignedIn(user);
  }

  Future<void> resendCode() => _repo.resendCode();

  /// Resets the password. The server revokes every token and does not sign
  /// in, so any local session is dropped too.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _repo.resetPassword(
      email: email,
      code: code,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await _clear();
  }

  /// Calls the endpoint, then always clears the token and the session, even if
  /// the call fails (offline, token already revoked).
  Future<void> logout() async {
    try {
      await _repo.logout();
    } on ApiException {
      // Ignored on purpose: signing out locally must always work.
    } finally {
      await _clear();
    }
  }

  /// Called when an authenticated request gets a 401 or a 403
  /// `account_deactivated` (the one branch for both): clears the token and
  /// signs out. A deactivated account leaves a one-shot notice for the login
  /// screen.
  Future<void> handleUnauthorized(ApiException error) async {
    if (error.code == 'account_deactivated') {
      ref.read(sessionNoticeProvider.notifier).set(messageFor(error));
    }
    if (state is SessionSignedOut) return;
    await _clear();
  }

  Future<void> _signIn(AuthResult result) async {
    await ref.read(tokenStoreProvider).write(result.token);
    state = SessionSignedIn(result.user);
  }

  Future<void> _clear() async {
    await ref.read(tokenStoreProvider).clear();
    state = const SessionSignedOut();
  }
}

/// One-shot message for the login screen after the server ended the session
/// (deactivated account). The login screen reads it, then clears it.
class SessionNotice extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String message) => state = message;

  void clear() => state = null;
}

final sessionNoticeProvider = NotifierProvider<SessionNotice, String?>(
  SessionNotice.new,
);

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

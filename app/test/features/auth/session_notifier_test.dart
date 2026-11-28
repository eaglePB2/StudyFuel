import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';

import '../../support/auth_fixtures.dart';
import '../../support/fakes.dart';

class _Setup {
  _Setup(this.adapter, {String? token}) : store = InMemoryTokenStore(token) {
    container = ProviderContainer(
      overrides: [
        tokenStoreProvider.overrideWithValue(store),
        dioProvider.overrideWith(
          (ref) => createApiClient(
            baseUrl: 'http://test/api',
            tokenStore: store,
            adapter: adapter,
            onUnauthorized: (e) =>
                ref.read(sessionProvider.notifier).handleUnauthorized(e),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
  }

  final FakeAdapter adapter;
  final InMemoryTokenStore store;
  late final ProviderContainer container;

  SessionNotifier get notifier => container.read(sessionProvider.notifier);
  SessionState get state => container.read(sessionProvider);

  /// Reads the provider (which starts the session check) and waits for it.
  Future<void> boot() async {
    container.read(sessionProvider);
    for (var i = 0; i < 50 && state is SessionLoading; i++) {
      await pumpEventQueue(times: 5);
    }
  }
}

ResponseBody _ok(Object body) => jsonResponse(200, body);

void main() {
  const me = 'GET /v1/auth/me';
  const login = 'POST /v1/auth/login';
  const logout = 'POST /v1/auth/logout';

  group('startup', () {
    test('no token: signed out, no request', () async {
      final s = _Setup(routedAdapter({}));
      expect(s.container.read(sessionProvider), isA<SessionLoading>());
      await s.boot();
      expect(s.state, isA<SessionSignedOut>());
      expect(s.adapter.requests, isEmpty);
    });

    test('valid token: signed in with /me user', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) => _ok({'user': userJson(verified: true)}),
        }),
        token: 'tok',
      );
      await s.boot();
      final state = s.state;
      expect(state, isA<SessionSignedIn>());
      expect(state.user!.id, 12);
      expect(s.adapter.requests.single.headers['Authorization'], 'Bearer tok');
    });

    test('401: token cleared, signed out', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) =>
              jsonResponse(401, {'message': 'x', 'code': 'unauthenticated'}),
        }),
        token: 'old',
      );
      await s.boot();
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });

    test('network error: keeps token, retryable startup error', () async {
      final s = _Setup(offlineAdapter(), token: 'tok');
      await s.boot();
      final state = s.state;
      expect(state, isA<SessionStartupError>());
      expect((state as SessionStartupError).error, isA<ApiNetworkException>());
      expect(await s.store.read(), 'tok');
    });

    test('retry after a startup error can succeed', () async {
      var online = false;
      final s = _Setup(
        FakeAdapter((o) {
          if (!online) {
            throw DioException(
              requestOptions: o,
              type: DioExceptionType.connectionError,
            );
          }
          return _ok({'user': userJson(verified: true)});
        }),
        token: 'tok',
      );
      await s.boot();
      expect(s.state, isA<SessionStartupError>());
      online = true;
      await s.notifier.start();
      expect(s.state, isA<SessionSignedIn>());
    });

    test('403 account_deactivated: token cleared, signed out', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) => jsonResponse(403, {
            'message': 'x',
            'code': 'account_deactivated',
          }),
        }),
        token: 'tok',
      );
      await s.boot();
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });
  });

  group('login and register', () {
    test('login stores the token and sets the user', () async {
      final s = _Setup(
        routedAdapter({
          login: (_) => _ok({
            'token': 'new',
            'user': userJson(role: 'merchant', verified: true),
          }),
        }),
      );
      await s.boot();
      await s.notifier.login(email: 'a@b.c', password: 'pw');
      expect(s.state.role, UserRole.merchant);
      expect(await s.store.read(), 'new');
    });

    test('login failure leaves the session signed out, no token', () async {
      final s = _Setup(
        routedAdapter({
          login: (_) => jsonResponse(422, {
            'message': 'x',
            'code': 'invalid_credentials',
          }),
        }),
      );
      await s.boot();
      await expectLater(
        s.notifier.login(email: 'a@b.c', password: 'bad'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            'invalid_credentials',
          ),
        ),
      );
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });

    test('register stores the token, user is unverified', () async {
      final s = _Setup(
        routedAdapter({
          'POST /v1/auth/register': (_) =>
              jsonResponse(201, {'token': 'reg', 'user': userJson()}),
        }),
      );
      await s.boot();
      await s.notifier.register(
        name: 'Aina',
        email: 'aina@student.example.edu',
        phone: '0123456789',
        password: 'pass1234',
        passwordConfirmation: 'pass1234',
      );
      final user = s.state.user!;
      expect(user.emailVerified, isFalse);
      expect(user.needsEmailVerification, isTrue);
      expect(await s.store.read(), 'reg');
    });
  });

  group('verify and resend', () {
    test('verifyEmail updates the user', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) => _ok({'user': userJson()}),
          'POST /v1/auth/email/verify': (_) =>
              _ok({'user': userJson(verified: true)}),
        }),
        token: 'tok',
      );
      await s.boot();
      expect(s.state.user!.emailVerified, isFalse);
      await s.notifier.verifyEmail('483920');
      expect(s.state.user!.emailVerified, isTrue);
    });

    test('wrong code throws and keeps the user unverified', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) => _ok({'user': userJson()}),
          'POST /v1/auth/email/verify': (_) =>
              jsonResponse(422, {'message': 'x', 'code': 'invalid_code'}),
        }),
        token: 'tok',
      );
      await s.boot();
      await expectLater(
        s.notifier.verifyEmail('000000'),
        throwsA(isA<ApiValidationException>()),
      );
      expect(s.state.user!.emailVerified, isFalse);
    });

    test('resendCode calls the endpoint', () async {
      final s = _Setup(
        routedAdapter({
          'POST /v1/auth/email/resend': (_) =>
              jsonResponse(202, {'message': 'ok'}),
        }),
      );
      await s.boot();
      await s.notifier.resendCode();
      expect(s.adapter.requests.single.path, '/v1/auth/email/resend');
    });
  });

  group('logout', () {
    Future<_Setup> signedIn(
      Map<String, ResponseBody Function(RequestOptions)> extra,
    ) async {
      final s = _Setup(
        routedAdapter({
          me: (_) => _ok({'user': userJson(verified: true)}),
          ...extra,
        }),
        token: 'tok',
      );
      await s.boot();
      expect(s.state, isA<SessionSignedIn>());
      return s;
    }

    test('success: endpoint called, token and state cleared', () async {
      final s = await signedIn({logout: (_) => jsonResponse(204)});
      await s.notifier.logout();
      expect(s.adapter.requests.last.path, '/v1/auth/logout');
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });

    test('call fails (server error): still cleared', () async {
      final s = await signedIn({logout: (_) => jsonResponse(500)});
      await s.notifier.logout();
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });

    test('call fails (offline): still cleared', () async {
      final s = _Setup(
        FakeAdapter((o) {
          if (o.method == 'GET') return _ok({'user': userJson(verified: true)});
          throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
          );
        }),
        token: 'tok',
      );
      await s.boot();
      await s.notifier.logout();
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });
  });

  group('401 on an authenticated call', () {
    test('signs out and clears the token', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) => _ok({'user': userJson()}),
          'POST /v1/auth/email/resend': (_) =>
              jsonResponse(401, {'message': 'x', 'code': 'unauthenticated'}),
        }),
        token: 'tok',
      );
      await s.boot();
      await expectLater(
        s.notifier.resendCode(),
        throwsA(isA<ApiUnauthorizedException>()),
      );
      await pumpEventQueue();
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });
  });

  group('password reset', () {
    test('does not sign in and drops any local session', () async {
      final s = _Setup(
        routedAdapter({
          me: (_) => _ok({'user': userJson(verified: true)}),
          'POST /v1/auth/password/reset': (_) => jsonResponse(204),
        }),
        token: 'tok',
      );
      await s.boot();
      await s.notifier.resetPassword(
        email: 'a@b.c',
        code: '483920',
        password: 'newpass12',
        passwordConfirmation: 'newpass12',
      );
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });

    test('while signed out stays signed out', () async {
      final s = _Setup(
        routedAdapter({
          'POST /v1/auth/password/reset': (_) => jsonResponse(204),
        }),
      );
      await s.boot();
      await s.notifier.resetPassword(
        email: 'a@b.c',
        code: '483920',
        password: 'newpass12',
        passwordConfirmation: 'newpass12',
      );
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
    });

    test('bad code throws and changes nothing', () async {
      final s = _Setup(
        routedAdapter({
          'POST /v1/auth/password/reset': (_) =>
              jsonResponse(422, {'message': 'x', 'code': 'invalid_code'}),
        }),
      );
      await s.boot();
      await expectLater(
        s.notifier.resetPassword(
          email: 'a@b.c',
          code: '1',
          password: 'p',
          passwordConfirmation: 'p',
        ),
        throwsA(isA<ApiValidationException>()),
      );
    });
  });
}

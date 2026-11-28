import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/data/auth_repository.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';
import '../../support/fakes.dart';

/// 200 bodies the contract never produces.
final _garbage = <String, Object?>{
  'null': null,
  'list': <Object>[],
  'empty object': <String, Object>{},
  'user is a string': {'token': 'tok', 'user': 'nope'},
  'unknown role': {'token': 'tok', 'user': userJson(role: 'wizard')},
  'missing token': {'user': userJson()},
  'missing user': {'token': 'tok'},
};

/// Same, minus the token cases, for endpoints that only return a user.
final _garbageUser = Map.of(_garbage)
  ..remove('missing token')
  ..['user missing fields'] = {
    'user': {'id': 1},
  };

AuthRepository _repo(FakeAdapter adapter) => AuthRepository(
  createApiClient(
    baseUrl: 'http://test/api',
    tokenStore: InMemoryTokenStore(),
    adapter: adapter,
  ),
);

Future<Object> _thrown(Future<Object?> Function() call) async {
  try {
    await call();
  } on Object catch (e) {
    return e;
  }
  fail('expected a failure');
}

class _ThrowingStore implements TokenStore {
  @override
  Future<String?> read() async => throw StateError('keystore broke');

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

class _Setup {
  _Setup(FakeAdapter adapter, {String? token})
    : store = InMemoryTokenStore(token) {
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

  final InMemoryTokenStore store;
  late final ProviderContainer container;

  SessionNotifier get notifier => container.read(sessionProvider.notifier);
  SessionState get state => container.read(sessionProvider);

  Future<void> boot() async {
    container.read(sessionProvider);
    for (var i = 0; i < 50 && state is SessionLoading; i++) {
      await pumpEventQueue(times: 5);
    }
  }
}

void main() {
  group('repository: 2xx with an unexpected body is ApiUnknownException', () {
    for (final entry in _garbageUser.entries) {
      test('me() / ${entry.key}', () async {
        final e = await _thrown(
          () => _repo(
            routedAdapter({
              'GET /v1/auth/me': (_) => jsonResponse(200, entry.value),
            }),
          ).me(),
        );
        expect(e, isA<ApiUnknownException>());
      });

      test('verifyEmail() / ${entry.key}', () async {
        final e = await _thrown(
          () => _repo(
            routedAdapter({
              'POST /v1/auth/email/verify': (_) =>
                  jsonResponse(200, entry.value),
            }),
          ).verifyEmail('123456'),
        );
        expect(e, isA<ApiUnknownException>());
      });
    }

    for (final entry in _garbage.entries) {
      test('login() / ${entry.key}', () async {
        final e = await _thrown(
          () => _repo(
            routedAdapter({
              'POST /v1/auth/login': (_) => jsonResponse(200, entry.value),
            }),
          ).login(email: 'a@b.c', password: 'pw'),
        );
        expect(e, isA<ApiUnknownException>());
      });

      test('register() / ${entry.key}', () async {
        final e = await _thrown(
          () =>
              _repo(
                routedAdapter({
                  'POST /v1/auth/register': (_) =>
                      jsonResponse(200, entry.value),
                }),
              ).register(
                name: 'n',
                email: 'a@b.c',
                phone: '+60123456789',
                password: 'p',
                passwordConfirmation: 'p',
              ),
        );
        expect(e, isA<ApiUnknownException>());
      });
    }

    test('empty token string is rejected', () async {
      final e = await _thrown(
        () => _repo(
          routedAdapter({
            'POST /v1/auth/login': (_) =>
                jsonResponse(200, {'token': '', 'user': userJson()}),
          }),
        ).login(email: 'a@b.c', password: 'pw'),
      );
      expect(e, isA<ApiUnknownException>());
    });

    test('a 422 is still an ApiValidationException', () async {
      final e = await _thrown(
        () =>
            _repo(
              routedAdapter({
                'POST /v1/auth/password/reset': (_) =>
                    jsonResponse(422, {'message': 'x', 'code': 'invalid_code'}),
              }),
            ).resetPassword(
              email: 'a@b.c',
              code: '1',
              password: 'p',
              passwordConfirmation: 'p',
            ),
      );
      expect(e, isA<ApiValidationException>());
      expect((e as ApiException).code, 'invalid_code');
    });
  });

  group('notifier: unexpected body', () {
    for (final entry in _garbageUser.entries) {
      test(
        'startup /me / ${entry.key}: SessionStartupError, token kept',
        () async {
          final s = _Setup(
            routedAdapter({
              'GET /v1/auth/me': (_) => jsonResponse(200, entry.value),
            }),
            token: 'tok',
          );
          await s.boot();
          final state = s.state;
          expect(state, isA<SessionStartupError>());
          expect(
            (state as SessionStartupError).error,
            isA<ApiUnknownException>(),
          );
          expect(await s.store.read(), 'tok');
        },
      );
    }

    for (final entry in _garbage.entries) {
      test('login / ${entry.key}: throws, nothing stored', () async {
        final s = _Setup(
          routedAdapter({
            'POST /v1/auth/login': (_) => jsonResponse(200, entry.value),
          }),
        );
        await s.boot();
        await expectLater(
          s.notifier.login(email: 'a@b.c', password: 'pw'),
          throwsA(isA<ApiUnknownException>()),
        );
        expect(s.state, isA<SessionSignedOut>());
        expect(await s.store.read(), isNull);
      });
    }

    test('startup survives a token store that throws', () async {
      final container = ProviderContainer(
        overrides: [tokenStoreProvider.overrideWithValue(_ThrowingStore())],
      );
      addTearDown(container.dispose);
      container.read(sessionProvider);
      for (var i = 0; i < 50; i++) {
        if (container.read(sessionProvider) is! SessionLoading) break;
        await pumpEventQueue(times: 5);
      }
      expect(container.read(sessionProvider), isA<SessionStartupError>());
    });
  });

  group('notifier: 403 account_deactivated ends the session', () {
    const deactivated = {'message': 'x', 'code': 'account_deactivated'};

    test('startup /me', () async {
      final s = _Setup(
        routedAdapter({
          'GET /v1/auth/me': (_) => jsonResponse(403, deactivated),
        }),
        token: 'tok',
      );
      await s.boot();
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
      expect(
        s.container.read(sessionNoticeProvider),
        messageFor(const ApiForbiddenException('x', 'account_deactivated')),
      );
    });

    test('authenticated /email/verify', () async {
      final s = _Setup(
        routedAdapter({
          'GET /v1/auth/me': (_) => jsonResponse(200, {'user': userJson()}),
          'POST /v1/auth/email/verify': (_) => jsonResponse(403, deactivated),
        }),
        token: 'tok',
      );
      await s.boot();
      expect(s.state, isA<SessionSignedIn>());
      await expectLater(
        s.notifier.verifyEmail('123456'),
        throwsA(isA<ApiForbiddenException>()),
      );
      await pumpEventQueue(times: 5);
      expect(s.state, isA<SessionSignedOut>());
      expect(await s.store.read(), isNull);
      expect(s.container.read(sessionNoticeProvider), isNotNull);
    });

    test('403 email_unverified does NOT sign out', () async {
      final s = _Setup(
        routedAdapter({
          'GET /v1/auth/me': (_) => jsonResponse(200, {'user': userJson()}),
          'POST /v1/auth/email/resend': (_) =>
              jsonResponse(403, {'message': 'x', 'code': 'email_unverified'}),
        }),
        token: 'tok',
      );
      await s.boot();
      await expectLater(
        s.notifier.resendCode(),
        throwsA(isA<ApiForbiddenException>()),
      );
      await pumpEventQueue(times: 5);
      expect(s.state, isA<SessionSignedIn>());
      expect(await s.store.read(), 'tok');
      expect(s.container.read(sessionNoticeProvider), isNull);
    });

    test('login 403 without a token does not set a notice', () async {
      final s = _Setup(
        routedAdapter({
          'POST /v1/auth/login': (_) => jsonResponse(403, deactivated),
        }),
      );
      await s.boot();
      await expectLater(
        s.notifier.login(email: 'a@b.c', password: 'pw'),
        throwsA(isA<ApiForbiddenException>()),
      );
      expect(s.container.read(sessionNoticeProvider), isNull);
    });
  });

  group('screens', () {
    final unexpected = messageFor(
      const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      ),
    );

    testWidgets('startup 200 garbage: splash offers Try again', (tester) async {
      await pumpAuthApp(
        tester,
        gatedRoutes({meRoute: (_) => jsonResponse(200, <Object>[])}),
        token: 'tok',
      );
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('startup 403 account_deactivated: login shows the banner', (
      tester,
    ) async {
      await pumpAuthApp(
        tester,
        gatedRoutes({
          meRoute: (_) => jsonResponse(403, {
            'message': 'x',
            'code': 'account_deactivated',
          }),
        }),
        token: 'tok',
      );
      final banner = tester.widget<SfInlineBanner>(find.byType(SfInlineBanner));
      expect(
        banner.message,
        messageFor(const ApiForbiddenException('x', 'account_deactivated')),
      );
      expect(banner.variant, SfBannerVariant.error);
    });

    testWidgets('login 200 garbage shows a banner', (tester) async {
      await pumpAuthApp(
        tester,
        gatedRoutes({loginRoute: (_) => jsonResponse(200, <Object>[])}),
      );
      await typeInto(tester, 'Email', 'aina@student.example.edu');
      await typeInto(tester, 'Password', 'secret123');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        unexpected,
      );
    });

    testWidgets('register 200 garbage shows a banner', (tester) async {
      await pumpAuthApp(
        tester,
        gatedRoutes({registerRoute: (_) => jsonResponse(200, <Object>[])}),
      );
      await tapText(tester, 'Create account');
      await tester.pumpAndSettle();
      await typeInto(tester, 'Full name', 'Aina Rahman');
      await typeInto(tester, 'University email', 'aina@student.example.edu');
      await typeInto(tester, 'Phone number', '0123456789');
      await typeInto(tester, 'Password', 'secret123');
      await typeInto(tester, 'Confirm password', 'secret123');
      await tapText(tester, 'Create account');
      await tester.pumpAndSettle();
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        unexpected,
      );
    });
  });
}

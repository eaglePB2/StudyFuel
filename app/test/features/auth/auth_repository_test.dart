import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/features/auth/data/auth_repository.dart';
import 'package:studyfuel/features/auth/user_role.dart';

import '../../support/auth_fixtures.dart';
import '../../support/fakes.dart';

AuthRepository _repo(FakeAdapter adapter) => AuthRepository(
  createApiClient(
    baseUrl: 'http://test/api',
    tokenStore: InMemoryTokenStore(),
    adapter: adapter,
  ),
);

Future<ApiException> _fails(Future<Object?> Function() call) async {
  try {
    await call();
  } on ApiException catch (e) {
    return e;
  }
  fail('expected an ApiException');
}

void main() {
  group('register', () {
    test('POSTs fields with device_name, returns token and user', () async {
      final adapter = FakeAdapter.json(201, {
        'token': 'tok',
        'user': userJson(),
      });
      final r = await _repo(adapter).register(
        name: 'Aina Rahman',
        email: 'aina@student.example.edu',
        phone: '012-345 6789',
        password: 'pass1234',
        passwordConfirmation: 'pass1234',
      );
      expect(r.token, 'tok');
      expect(r.user.role, UserRole.student);
      expect(r.user.emailVerified, isFalse);
      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.path, '/v1/auth/register');
      expect(req.data, {
        'name': 'Aina Rahman',
        'email': 'aina@student.example.edu',
        'phone': '012-345 6789',
        'password': 'pass1234',
        'password_confirmation': 'pass1234',
        'device_name': 'Studyfuel app',
      });
    });

    test('422 with errors becomes ApiValidationException', () async {
      final adapter = FakeAdapter.json(422, {
        'message': 'Invalid',
        'errors': {
          'email': ['Use a university email'],
        },
      });
      final e = await _fails(
        () => _repo(adapter).register(
          name: 'a',
          email: 'a@gmail.com',
          phone: '1',
          password: 'x',
          passwordConfirmation: 'x',
        ),
      );
      expect(e, isA<ApiValidationException>());
      expect((e as ApiValidationException).fieldErrors['email'], [
        'Use a university email',
      ]);
      expect(e.code, isNull);
    });
  });

  group('login', () {
    test(
      'POSTs credentials with device_name, returns token and user',
      () async {
        final adapter = FakeAdapter.json(200, {
          'token': 'tok',
          'user': userJson(role: 'merchant', verified: true),
        });
        final r = await _repo(adapter)
            .login(email: 'a@b.c', password: 'secret123');
        expect(r.token, 'tok');
        expect(r.user.role, UserRole.merchant);
        final req = adapter.requests.single;
        expect(req.path, '/v1/auth/login');
        expect(req.data, {
          'email': 'a@b.c',
          'password': 'secret123',
          'device_name': 'Studyfuel app',
        });
      },
    );

    test('device name is configurable', () async {
      final adapter = FakeAdapter.json(200, {'token': 't', 'user': userJson()});
      final repo = AuthRepository(
        createApiClient(
          baseUrl: 'http://test/api',
          tokenStore: InMemoryTokenStore(),
          adapter: adapter,
        ),
        deviceName: 'Pixel 8',
      );
      await repo.login(email: 'a@b.c', password: 'x');
      expect((adapter.requests.single.data as Map)['device_name'], 'Pixel 8');
    });

    test('422 code-only invalid_credentials exposes the code', () async {
      final adapter = FakeAdapter.json(422, {
        'message': 'Wrong',
        'code': 'invalid_credentials',
      });
      final e = await _fails(
        () => _repo(adapter).login(email: 'a@b.c', password: 'x'),
      );
      expect(e, isA<ApiValidationException>());
      expect(e.code, 'invalid_credentials');
      expect((e as ApiValidationException).fieldErrors, isEmpty);
    });

    test('403 account_deactivated exposes the code', () async {
      final adapter = FakeAdapter.json(403, {
        'message': 'Off',
        'code': 'account_deactivated',
      });
      final e = await _fails(
        () => _repo(adapter).login(email: 'a@b.c', password: 'x'),
      );
      expect(e, isA<ApiForbiddenException>());
      expect(e.code, 'account_deactivated');
    });

    test('429 carries retry_after', () async {
      final adapter = FakeAdapter.json(429, {
        'message': 'Slow down',
        'code': 'throttled',
        'retry_after': 42,
      });
      final e = await _fails(
        () => _repo(adapter).login(email: 'a@b.c', password: 'x'),
      );
      expect(e, isA<ApiThrottledException>());
      expect(e.code, 'throttled');
      expect(e.retryAfter, 42);
    });
  });

  group('me', () {
    test('GET /me returns the user', () async {
      final adapter = FakeAdapter.json(200, {'user': userJson(verified: true)});
      final u = await _repo(adapter).me();
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/v1/auth/me');
      expect(u.id, 12);
      expect(u.phone, '+60123456789');
      expect(u.emailVerified, isTrue);
      expect(u.createdAt, DateTime.utc(2026, 11, 28, 10));
    });

    test('null phone is allowed', () async {
      final json = userJson(role: 'admin', verified: true)..['phone'] = null;
      final u = await _repo(FakeAdapter.json(200, {'user': json})).me();
      expect(u.phone, isNull);
      expect(u.role, UserRole.admin);
    });

    test('401 is unauthorized with code unauthenticated', () async {
      final adapter = FakeAdapter.json(401, {
        'message': 'No',
        'code': 'unauthenticated',
      });
      final e = await _fails(() => _repo(adapter).me());
      expect(e, isA<ApiUnauthorizedException>());
      expect(e.code, 'unauthenticated');
    });
  });

  group('verifyEmail', () {
    test('POSTs the code and returns the verified user', () async {
      final adapter = FakeAdapter.json(200, {'user': userJson(verified: true)});
      final u = await _repo(adapter).verifyEmail('483920');
      expect(adapter.requests.single.path, '/v1/auth/email/verify');
      expect(adapter.requests.single.data, {'code': '483920'});
      expect(u.emailVerified, isTrue);
    });

    for (final code in ['invalid_code', 'code_expired', 'too_many_attempts']) {
      test('422 $code exposes the code', () async {
        final adapter = FakeAdapter.json(422, {'message': 'x', 'code': code});
        final e = await _fails(() => _repo(adapter).verifyEmail('1'));
        expect(e, isA<ApiValidationException>());
        expect(e.code, code);
      });
    }

    test('403 email_unverified exposes the code', () async {
      final adapter = FakeAdapter.json(403, {
        'message': 'x',
        'code': 'email_unverified',
      });
      final e = await _fails(() => _repo(adapter).verifyEmail('1'));
      expect(e.code, 'email_unverified');
    });
  });

  group('resendCode', () {
    test('POSTs /email/resend', () async {
      final adapter = FakeAdapter.json(202, {'message': 'sent'});
      await _repo(adapter).resendCode();
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/auth/email/resend');
    });

    test('429 carries retry_after', () async {
      final adapter = FakeAdapter.json(429, {
        'message': 'wait',
        'code': 'throttled',
        'retry_after': 60,
      });
      final e = await _fails(() => _repo(adapter).resendCode());
      expect(e.retryAfter, 60);
    });
  });

  group('logout', () {
    test('POSTs /logout and accepts 204', () async {
      final adapter = FakeAdapter((_) => jsonResponse(204));
      await _repo(adapter).logout();
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/auth/logout');
    });
  });

  group('forgotPassword', () {
    test('POSTs the email and accepts 202', () async {
      final adapter = FakeAdapter.json(202, {'message': 'ok'});
      await _repo(adapter).forgotPassword('a@b.c');
      expect(adapter.requests.single.path, '/v1/auth/password/forgot');
      expect(adapter.requests.single.data, {'email': 'a@b.c'});
    });
  });

  group('resetPassword', () {
    test('POSTs all fields and accepts 204', () async {
      final adapter = FakeAdapter((_) => jsonResponse(204));
      await _repo(adapter).resetPassword(
        email: 'a@b.c',
        code: '483920',
        password: 'newpass12',
        passwordConfirmation: 'newpass12',
      );
      expect(adapter.requests.single.path, '/v1/auth/password/reset');
      expect(adapter.requests.single.data, {
        'email': 'a@b.c',
        'code': '483920',
        'password': 'newpass12',
        'password_confirmation': 'newpass12',
      });
    });

    test('422 invalid_code exposes the code', () async {
      final adapter = FakeAdapter.json(422, {
        'message': 'x',
        'code': 'invalid_code',
      });
      final e = await _fails(
        () => _repo(adapter).resetPassword(
          email: 'a@b.c',
          code: '1',
          password: 'p',
          passwordConfirmation: 'p',
        ),
      );
      expect(e.code, 'invalid_code');
    });
  });

  test('network failure is ApiNetworkException', () async {
    final e = await _fails(() => _repo(offlineAdapter()).me());
    expect(e, isA<ApiNetworkException>());
  });

  test('errors never leak as DioException', () async {
    try {
      await _repo(FakeAdapter.json(500)).me();
      fail('expected failure');
    } on DioException {
      fail('should be ApiException');
    } on ApiException catch (e) {
      expect(e, isA<ApiServerException>());
    }
  });
}

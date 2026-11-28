import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/api/token_store.dart';

import '../../support/fakes.dart';

Dio _dio(FakeAdapter adapter, [TokenStore? store]) => createApiClient(
  baseUrl: 'http://test/api',
  tokenStore: store ?? InMemoryTokenStore(),
  adapter: adapter,
);

FakeAdapter _throwing(DioExceptionType type) =>
    FakeAdapter((o) => throw DioException(requestOptions: o, type: type));

Future<ApiException> _failure(Dio dio) async {
  try {
    await dio.get<dynamic>('/x');
  } on DioException catch (e) {
    return ApiException.of(e);
  }
  fail('expected a failure');
}

void main() {
  group('error mapping', () {
    test('401 is unauthorized', () async {
      final e = await _failure(_dio(FakeAdapter.json(401)));
      expect(e, isA<ApiUnauthorizedException>());
    });

    test('403 is forbidden', () async {
      final e = await _failure(_dio(FakeAdapter.json(403)));
      expect(e, isA<ApiForbiddenException>());
    });

    test('422 carries field errors', () async {
      final adapter = FakeAdapter.json(422, {
        'message': 'Invalid',
        'errors': {
          'email': ['Taken', 'Bad domain'],
        },
      });
      final e = await _failure(_dio(adapter));
      expect(e, isA<ApiValidationException>());
      final v = e as ApiValidationException;
      expect(v.message, 'Invalid');
      expect(v.fieldErrors['email'], ['Taken', 'Bad domain']);
    });

    test('429 is throttled with retry_after and code', () async {
      final e = await _failure(
        _dio(
          FakeAdapter.json(429, {
            'message': 'Slow',
            'code': 'throttled',
            'retry_after': 17,
          }),
        ),
      );
      expect(e, isA<ApiThrottledException>());
      expect(e.code, 'throttled');
      expect(e.retryAfter, 17);
    });

    test('429 without a body still maps to throttled', () async {
      final e = await _failure(_dio(FakeAdapter.json(429)));
      expect(e, isA<ApiThrottledException>());
      expect(e.retryAfter, isNull);
    });

    test('code is exposed on 401, 403 and code-only 422', () async {
      final e401 = await _failure(
        _dio(
          FakeAdapter.json(401, {'message': 'm', 'code': 'unauthenticated'}),
        ),
      );
      expect(e401.code, 'unauthenticated');
      final e403 = await _failure(
        _dio(
          FakeAdapter.json(403, {'message': 'm', 'code': 'email_unverified'}),
        ),
      );
      expect(e403.code, 'email_unverified');
      final e422 = await _failure(
        _dio(FakeAdapter.json(422, {'message': 'm', 'code': 'code_expired'})),
      );
      expect(e422, isA<ApiValidationException>());
      expect(e422.code, 'code_expired');
      expect((e422 as ApiValidationException).fieldErrors, isEmpty);
    });

    test('code is null without one in the body', () async {
      expect((await _failure(_dio(FakeAdapter.json(401)))).code, isNull);
    });

    test('500 and 503 are server errors', () async {
      for (final code in [500, 503]) {
        final e = await _failure(_dio(FakeAdapter.json(code)));
        expect(e, isA<ApiServerException>());
        expect((e as ApiServerException).statusCode, code);
      }
    });

    test('other 4xx is unknown', () async {
      final e = await _failure(_dio(FakeAdapter.json(404)));
      expect(e, isA<ApiUnknownException>());
    });

    test('timeout is a network error flagged as timeout', () async {
      final e = await _failure(
        _dio(_throwing(DioExceptionType.receiveTimeout)),
      );
      expect(e, isA<ApiNetworkException>());
      expect((e as ApiNetworkException).isTimeout, isTrue);
    });

    test('connection error is a network error', () async {
      final e = await _failure(
        _dio(_throwing(DioExceptionType.connectionError)),
      );
      expect(e, isA<ApiNetworkException>());
      expect((e as ApiNetworkException).isTimeout, isFalse);
    });
  });

  group('unauthorized hook', () {
    test('fires on 401 only when a token was sent', () async {
      var calls = 0;
      final store = InMemoryTokenStore();
      final dio = createApiClient(
        baseUrl: 'http://test/api',
        tokenStore: store,
        adapter: FakeAdapter.json(401),
        onUnauthorized: (_) => calls++,
      );
      await _failure(dio);
      expect(calls, 0);
      await store.write('t');
      await _failure(dio);
      expect(calls, 1);
    });
  });

  group('bearer token', () {
    test('no header without a token', () async {
      final adapter = FakeAdapter.json(200);
      await _dio(adapter).get<dynamic>('/x');
      expect(
        adapter.requests.single.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('header present once a token is stored, gone after clear', () async {
      final store = InMemoryTokenStore();
      final adapter = FakeAdapter.json(200);
      final dio = _dio(adapter, store);
      await store.write('abc');
      await dio.get<dynamic>('/x');
      expect(adapter.requests.last.headers['Authorization'], 'Bearer abc');
      await store.clear();
      await dio.get<dynamic>('/x');
      expect(
        adapter.requests.last.headers.containsKey('Authorization'),
        isFalse,
      );
    });
  });

  group('HealthRepository', () {
    test('ok on 200 and calls /health', () async {
      final adapter = FakeAdapter.json(200, {'status': 'ok'});
      final status = await HealthRepository(_dio(adapter)).check();
      expect(status, HealthStatus.ok);
      expect(adapter.requests.single.path, '/health');
    });

    test('down on 500 without throwing', () async {
      final repo = HealthRepository(_dio(FakeAdapter.json(500)));
      expect(await repo.check(), HealthStatus.down);
    });

    test('down on connection failure without throwing', () async {
      final repo = HealthRepository(
        _dio(_throwing(DioExceptionType.connectionError)),
      );
      expect(await repo.check(), HealthStatus.down);
    });

    test('down on any unexpected error', () async {
      final repo = HealthRepository(
        _dio(FakeAdapter((_) => throw StateError('boom'))),
      );
      expect(await repo.check(), HealthStatus.down);
    });
  });
}

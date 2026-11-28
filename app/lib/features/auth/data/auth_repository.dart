import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/data/user.dart';

/// Token plus user, returned by register and login.
typedef AuthResult = ({String token, User user});

/// Sent as `device_name` so a user can tell their tokens apart.
final deviceNameProvider = Provider<String>((ref) => 'Studyfuel app');

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(dioProvider),
    deviceName: ref.watch(deviceNameProvider),
  ),
);

/// The 8 endpoints of docs/api/auth-v1.md. Every failure is thrown as an
/// [ApiException].
class AuthRepository {
  const AuthRepository(this._dio, {this.deviceName = 'Studyfuel app'});

  static const _base = '/v1/auth';

  final Dio _dio;
  final String deviceName;

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) {
    return _send(
      () => _dio.post<dynamic>(
        '$_base/register',
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'device_name': deviceName,
        },
      ),
      _authResult,
    );
  }

  Future<AuthResult> login({required String email, required String password}) {
    return _send(
      () => _dio.post<dynamic>(
        '$_base/login',
        data: {'email': email, 'password': password, 'device_name': deviceName},
      ),
      _authResult,
    );
  }

  Future<void> logout() => _send(() => _dio.post<dynamic>('$_base/logout'));

  Future<User> me() => _send(() => _dio.get<dynamic>('$_base/me'), _user);

  /// Already verified: the server answers 200 and does nothing.
  Future<User> verifyEmail(String code) {
    return _send(
      () => _dio.post<dynamic>('$_base/email/verify', data: {'code': code}),
      _user,
    );
  }

  Future<void> resendCode() =>
      _send(() => _dio.post<dynamic>('$_base/email/resend'));

  /// Always succeeds (202) whether or not the account exists.
  Future<void> forgotPassword(String email) => _send(
    () => _dio.post<dynamic>('$_base/password/forgot', data: {'email': email}),
  );

  /// Revokes every token of the user server-side; does not sign in. The server
  /// answers only `invalid_code` for any bad email/code pair.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) => _send(
    () => _dio.post<dynamic>(
      '$_base/password/reset',
      data: {
        'email': email,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    ),
  );

  /// The single place that sends a request and decodes its body. Transport
  /// failures become the mapped [ApiException]; a 2xx body that cannot be
  /// decoded (null, wrong shape, unknown role, missing token) becomes
  /// [ApiUnknownException].
  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call, [
    T Function(Object? body)? decode,
  ]) async {
    final Response<dynamic> response;
    try {
      response = await call();
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    if (decode == null) return null as T;
    try {
      return decode(response.data);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }

  static Map<String, dynamic> _map(Object? body) =>
      (body! as Map).cast<String, dynamic>();

  static User _user(Object? body) => User.fromJson(_map(_map(body)['user']));

  static AuthResult _authResult(Object? body) {
    final token = _map(body)['token']! as String;
    if (token.isEmpty) throw const FormatException('empty token');
    return (token: token, user: _user(body));
  }
}

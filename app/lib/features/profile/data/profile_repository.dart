import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/profile/data/profile_stats.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(dioProvider)),
);

/// The endpoints of docs/api/profile-v1.md. Every failure is thrown as an
/// [ApiException]; calls that return a User return it so the caller can feed
/// the session.
class ProfileRepository {
  const ProfileRepository(this._dio);

  static const _base = '/v1/me';

  final Dio _dio;

  /// [phone] null clears it.
  Future<User> updateProfile({required String name, required String? phone}) =>
      _send(
        () => _dio.patch<dynamic>(
          _base,
          data: <String, dynamic>{'name': name, 'phone': phone},
        ),
        _user,
      );

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) => _send(
    () => _dio.put<dynamic>(
      '$_base/password',
      data: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    ),
  );

  Future<User> uploadAvatar({required String path, required String filename}) =>
      _send(
        () async => _dio.post<dynamic>(
          '$_base/avatar',
          data: FormData.fromMap({
            'avatar': await MultipartFile.fromFile(path, filename: filename),
          }),
        ),
        _user,
      );

  Future<User> removeAvatar() =>
      _send(() => _dio.delete<dynamic>('$_base/avatar'), _user);

  Future<ProfileStats> stats() => _send(
    () => _dio.get<dynamic>('$_base/stats'),
    (b) => ProfileStats.fromJson(asMap(asMap(b)['data'])),
  );

  /// Transport failures become the mapped [ApiException]; an undecodable 2xx
  /// body becomes [ApiUnknownException].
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

  static User _user(Object? body) => User.fromJson(asMap(asMap(body)['user']));
}

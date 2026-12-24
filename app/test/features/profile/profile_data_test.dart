import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';
import 'package:studyfuel/features/profile/data/profile_stats.dart';
import 'package:studyfuel/features/profile/profile_header.dart';

import '../../support/auth_fixtures.dart';
import '../../support/browse_fixtures.dart' show browseDio;
import '../../support/fakes.dart';
import '../../support/profile_fixtures.dart';

ProfileRepository _repo(FakeAdapter adapter) =>
    ProfileRepository(browseDio(adapter));

void main() {
  group('models', () {
    test('User.fromJson reads avatar_url', () {
      expect(
        User.fromJson(profileUserJson(avatar: avatarUrl)).avatarUrl,
        avatarUrl,
      );
    });

    test('User.fromJson without a photo (null or missing key)', () {
      expect(User.fromJson(profileUserJson()).avatarUrl, isNull);
      expect(User.fromJson(userJson()).avatarUrl, isNull);
    });

    test('ProfileStats.fromJson', () {
      final s = ProfileStats.fromJson(
        statsJson()['data'] as Map<String, dynamic>,
      );
      expect(s.ordersCollected, 7);
      expect(s.memberSince.toUtc(), DateTime.utc(2026, 11, 15, 2));
    });

    test('statsLine pluralises and names the month', () {
      final since = DateTime.utc(2026, 11, 15, 2);
      expect(
        statsLine(ProfileStats(ordersCollected: 7, memberSince: since)),
        '7 orders collected · Member since Nov 2026',
      );
      expect(
        statsLine(ProfileStats(ordersCollected: 1, memberSince: since)),
        startsWith('1 order collected'),
      );
    });

    test('statsLine names the month in campus time, not the input zone', () {
      String month(DateTime d) =>
          statsLine(ProfileStats(ordersCollected: 2, memberSince: d));
      // 16:00 UTC on 30 Nov is 00:00 on 1 Dec at the campus.
      expect(
        month(DateTime.utc(2026, 11, 30, 16)),
        endsWith('Member since Dec 2026'),
      );
      expect(
        month(DateTime.utc(2026, 11, 30, 15, 59)),
        endsWith('Member since Nov 2026'),
      );
      // 09:00 -07:00 on 30 Nov is 00:00 on 1 Dec at the campus.
      expect(
        month(DateTime.parse('2026-11-30T09:00:00-07:00')),
        endsWith('Member since Dec 2026'),
      );
    });
  });

  group('ProfileRepository requests', () {
    test('updateProfile PATCHes name and a null phone', () async {
      final adapter = routedAdapter({
        'PATCH /v1/me': (_) => jsonResponse(200, {'user': profileUserJson()}),
      });
      final user = await _repo(adapter)
          .updateProfile(name: 'Aina', phone: null);
      expect(user.name, 'Aina Rahman');
      expect(adapter.requests.single.data, {'name': 'Aina', 'phone': null});
    });

    test('changePassword PUTs the three fields and returns on 204', () async {
      final adapter = routedAdapter({
        'PUT /v1/me/password': (_) => jsonResponse(204),
      });
      await _repo(adapter).changePassword(
        currentPassword: 'Old1pass',
        password: 'New1pass!',
        passwordConfirmation: 'New1pass!',
      );
      expect(adapter.requests.single.data, {
        'current_password': 'Old1pass',
        'password': 'New1pass!',
        'password_confirmation': 'New1pass!',
      });
    });

    test('uploadAvatar POSTs multipart field "avatar"', () async {
      final dir = Directory.systemTemp.createTempSync('sf_avatar');
      addTearDown(() {
        try {
          dir.deleteSync(recursive: true);
        } on FileSystemException {
          // Windows keeps the lazily opened file locked until GC.
        }
      });
      final file = File('${dir.path}/me.jpg')..writeAsBytesSync([1, 2, 3]);
      final adapter = routedAdapter({
        'POST /v1/me/avatar': (_) =>
            jsonResponse(200, {'user': profileUserJson(avatar: avatarUrl)}),
      });
      final user = await _repo(adapter)
          .uploadAvatar(path: file.path, filename: 'me.jpg');
      final body = adapter.requests.single.data as FormData;
      expect(body.files.single.key, 'avatar');
      expect(body.files.single.value.filename, 'me.jpg');
      expect(user.avatarUrl, avatarUrl);
    });

    test('removeAvatar DELETEs and returns the user', () async {
      final adapter = routedAdapter({
        'DELETE /v1/me/avatar': (_) =>
            jsonResponse(200, {'user': profileUserJson()}),
      });
      expect((await _repo(adapter).removeAvatar()).avatarUrl, isNull);
    });

    test('stats GETs and unwraps data', () async {
      final adapter = routedAdapter({
        'GET /v1/me/stats': (_) => jsonResponse(200, statsJson(orders: 3)),
      });
      expect((await _repo(adapter).stats()).ordersCollected, 3);
    });

    test('422 becomes ApiValidationException with field errors', () async {
      final adapter = routedAdapter({
        'PUT /v1/me/password': (_) => jsonResponse(422, {
          'message': 'The given data was invalid.',
          'errors': {
            'current_password': ['The password is incorrect.'],
          },
        }),
      });
      await expectLater(
        _repo(adapter).changePassword(
          currentPassword: 'x',
          password: 'y',
          passwordConfirmation: 'y',
        ),
        throwsA(
          isA<ApiValidationException>().having(
            (e) => e.fieldErrors['current_password'],
            'current_password',
            ['The password is incorrect.'],
          ),
        ),
      );
    });

    test('an undecodable 2xx body is ApiUnknownException', () async {
      final adapter = routedAdapter({
        'PATCH /v1/me': (_) => jsonResponse(200, {'nope': 1}),
      });
      await expectLater(
        _repo(adapter).updateProfile(name: 'A', phone: null),
        throwsA(isA<ApiUnknownException>()),
      );
    });
  });
}

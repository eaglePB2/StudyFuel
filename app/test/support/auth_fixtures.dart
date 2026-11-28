import 'dart:convert';

import 'package:dio/dio.dart';

import 'fakes.dart';

/// User resource JSON per docs/api/auth-v1.md.
Map<String, dynamic> userJson({
  String role = 'student',
  bool verified = false,
  int id = 12,
}) => {
  'id': id,
  'name': 'Aina Rahman',
  'email': 'aina@student.example.edu',
  'phone': '+60123456789',
  'role': role,
  'email_verified': verified,
  'created_at': '2026-11-28T10:00:00Z',
};

ResponseBody jsonResponse(int status, [Object? body]) =>
    ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// Adapter that routes by `METHOD /path` (path without the base URL).
/// Unrouted requests answer 404.
FakeAdapter routedAdapter(
  Map<String, ResponseBody Function(RequestOptions o)> routes,
) => FakeAdapter((o) {
  final route = routes['${o.method} ${o.path}'];
  return route == null ? jsonResponse(404, {'message': 'nope'}) : route(o);
});

/// Adapter whose every call fails like an unreachable server.
FakeAdapter offlineAdapter() => FakeAdapter(
  (o) => throw DioException(
    requestOptions: o,
    type: DioExceptionType.connectionError,
  ),
);

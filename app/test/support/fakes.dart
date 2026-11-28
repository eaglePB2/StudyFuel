import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// Hand-written Dio adapter: replies with [handler] and records requests.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  /// Replies with a fixed status and JSON body.
  FakeAdapter.json(int status, [Object? body])
    : handler = ((_) => ResponseBody.fromString(
        jsonEncode(body ?? <String, dynamic>{}),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ));

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Session fixed to [role] from the start.
class FakeSessionNotifier extends SessionNotifier {
  FakeSessionNotifier(this.role);

  final UserRole? role;

  @override
  SessionState build() => SessionState(role: role);
}

class FakeHealthRepository implements HealthRepository {
  const FakeHealthRepository(this.status);

  final HealthStatus status;

  @override
  Future<HealthStatus> check() async => status;
}

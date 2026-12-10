import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/profile/data/faq.dart';

final faqRepositoryProvider = Provider<FaqRepository>(
  (ref) => FaqRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

/// `GET /v1/faq` (public) with the last good response kept in
/// shared_preferences, so the screen works offline after the first load.
class FaqRepository {
  const FaqRepository(this._dio, this._prefs);

  static const cacheKey = 'faq_cache';

  final Dio _dio;
  final SharedPreferences _prefs;

  /// The cached categories; null when there is none or it is unreadable.
  List<FaqCategory>? cached() {
    final raw = _prefs.getString(cacheKey);
    if (raw == null) return null;
    try {
      return FaqCategory.listFromBody(jsonDecode(raw));
    } on Object {
      return null;
    }
  }

  /// Fetches and caches. Failures are thrown as an [ApiException].
  Future<List<FaqCategory>> fetch() async {
    final Response<dynamic> response;
    try {
      response = await _dio.get<dynamic>('/v1/faq');
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    try {
      final categories = FaqCategory.listFromBody(response.data);
      await _prefs.setString(cacheKey, jsonEncode(response.data));
      return categories;
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }
}

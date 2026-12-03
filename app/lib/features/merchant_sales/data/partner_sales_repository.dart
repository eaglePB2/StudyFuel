import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';

final partnerSalesRepositoryProvider = Provider<PartnerSalesRepository>(
  (ref) => PartnerSalesRepository(ref.watch(dioProvider)),
);

/// A downloaded CSV: the server's file name and the raw bytes.
class SalesExport {
  const SalesExport(this.filename, this.bytes);

  final String filename;
  final Uint8List bytes;
}

/// The endpoints of docs/api/partner-dashboard-v1.md. Failures are thrown as
/// [ApiException].
class PartnerSalesRepository {
  const PartnerSalesRepository(this._dio);

  static const _base = '/v1/partner';

  final Dio _dio;

  Future<SalesDashboard> dashboard(SalesRange range) => _send(
    () => _dio.get<dynamic>(
      '$_base/dashboard',
      queryParameters: {'range': range.api},
    ),
    (b) => SalesDashboard.fromJson(asMap(b)['data']),
  );

  Future<PagedResult<PartnerReview>> reviews({int page = 1}) => _send(
    () => _dio.get<dynamic>('$_base/reviews', queryParameters: {'page': page}),
    (b) => PagedResult.fromJson(b, PartnerReview.fromJson),
  );

  /// The bearer token rides on the shared client. Bytes, not text: the file
  /// starts with a UTF-8 BOM that must reach the share sheet untouched.
  Future<SalesExport> exportCsv(SalesRange range) async {
    final Response<List<int>> response;
    try {
      response = await _dio.get<List<int>>(
        '$_base/dashboard/export',
        queryParameters: {'range': range.api},
        options: Options(responseType: ResponseType.bytes),
      );
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    return SalesExport(
      exportFilename(
        response.headers.value('content-disposition'),
        'studyfuel-sales-${range.api}.csv',
      ),
      Uint8List.fromList(response.data ?? const []),
    );
  }

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Object? body) parse,
  ) async {
    final Response<dynamic> response;
    try {
      response = await call();
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    try {
      return parse(response.data);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }
}

/// The `filename="..."` of a Content-Disposition header, kept to safe
/// characters so a server value can never escape the temp directory; [fallback]
/// when absent or empty after cleaning.
String exportFilename(String? header, String fallback) {
  final raw = RegExp(r'filename="?([^";]+)"?')
      .firstMatch(header ?? '')
      ?.group(1);
  final clean = raw?.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  return clean == null || clean.replaceAll('.', '').isEmpty ? fallback : clean;
}

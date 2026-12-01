import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/orders/orders_messages.dart';

void main() {
  String m(ApiException e) => OrdersMessages.messageFor(e);

  test('order_not_collected and not_found by code', () {
    expect(
      m(const ApiValidationException('x', code: 'order_not_collected')),
      'You can rate items once the order is collected.',
    );
    expect(m(const ApiUnknownException('x', 'not_found')), contains('find'));
  });

  test('validation, forbidden, network, timeout, throttled, server', () {
    expect(m(const ApiValidationException('x')), contains('1 to 5'));
    expect(m(const ApiForbiddenException()), contains('students'));
    expect(m(const ApiNetworkException()), contains('Could not reach'));
    expect(m(const ApiNetworkException(isTimeout: true)), contains('too long'));
    expect(m(const ApiThrottledException()), contains('Too many'));
    expect(m(const ApiServerException(500)), contains('our side'));
    expect(m(const ApiUnauthorizedException()), contains('session'));
  });

  test('unknown never shows server text', () {
    expect(
      m(const ApiUnknownException('raw')),
      'Something went wrong. Please try again.',
    );
  });
}

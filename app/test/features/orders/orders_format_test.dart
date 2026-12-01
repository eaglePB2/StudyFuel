import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 12);

  String ago(Duration d) => relativeDate(now.subtract(d), now);

  test('relativeDate picks the largest unit and pluralises', () {
    expect(ago(const Duration(seconds: 20)), 'Just now');
    expect(ago(const Duration(minutes: 1)), '1 minute ago');
    expect(ago(const Duration(minutes: 59)), '59 minutes ago');
    expect(ago(const Duration(hours: 1)), '1 hour ago');
    expect(ago(const Duration(hours: 23)), '23 hours ago');
    expect(ago(const Duration(days: 1)), '1 day ago');
    expect(ago(const Duration(days: 2)), '2 days ago');
    expect(ago(const Duration(days: 29)), '29 days ago');
    expect(ago(const Duration(days: 30)), '1 month ago');
    expect(ago(const Duration(days: 90)), '3 months ago');
    expect(ago(const Duration(days: 400)), '1 year ago');
  });

  test('a time in the future (clock skew) reads as just now', () {
    expect(relativeDate(now.add(const Duration(minutes: 5)), now), 'Just now');
  });

  test('spokenCode spells the code for a screen reader', () {
    expect(spokenCode('SF-7K3Q9P'), 'S F, 7, K, 3, Q, 9, P');
  });
}

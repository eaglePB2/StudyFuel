import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';
import 'package:studyfuel/features/shared/admin_hidden.dart';

import '../support/partner_menu_harness.dart';
import '../support/partner_sales_harness.dart';
import '../support/partner_store_harness.dart';

void main() {
  test('AdminHidden: absent, null and junk are not hidden; never throws', () {
    expect(AdminHidden.tryParse(null), isNull);
    expect(AdminHidden.tryParse('x'), isNull);
    expect(AdminHidden.tryParse(<String, dynamic>{})?.reason, '');
    expect(AdminHidden.tryParse({'reason': 3})?.reason, '');
    expect(AdminHidden.tryParse({'reason': ' Bad '})?.reason, 'Bad');
  });

  group('PartnerFood.admin_hidden', () {
    test('absent or null = not hidden', () {
      final j = foodJson()..remove('admin_hidden');
      expect(food().adminHidden, isNull);
      expect(food().countsAsOn, isTrue);
      expect(PartnerFood.fromJson(j).adminHidden, isNull);
    });

    test('set = hidden, counts as off even when active', () {
      final f = food(hiddenReason: 'Bad photo');
      expect(f.adminHidden?.reason, 'Bad photo');
      expect(f.isActive, isTrue);
      expect(f.countsAsOn, isFalse);
    });
  });

  group('PartnerStore.admin_hidden', () {
    test('absent or null = not hidden', () {
      expect(storeOf().adminHidden, isNull);
      expect(
        PartnerStore.fromJson(storeJson()..remove('admin_hidden')).adminHidden,
        isNull,
      );
    });

    test('set carries the reason', () {
      expect(storeOf(hiddenReason: 'Hygiene').adminHidden?.reason, 'Hygiene');
    });
  });

  group('PartnerReview.hidden', () {
    test('absent or null = visible', () {
      expect(review().hidden, isNull);
      expect(
        PartnerReview.fromJson(reviewJson()..remove('hidden')).hidden,
        isNull,
      );
    });

    test('set carries the reason', () {
      final r = PartnerReview.fromJson(reviewJson(hiddenReason: 'Abuse'));
      expect(r.hidden?.reason, 'Abuse');
    });
  });
}

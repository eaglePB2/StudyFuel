import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/merchant_menu/food_validators.dart';
import 'package:studyfuel/features/merchant_menu/money_input.dart';
import 'package:studyfuel/features/merchant_menu/providers/food_save.dart';
import 'package:studyfuel/features/merchant_menu/tag_rules.dart';

import '../../support/partner_menu_harness.dart';

void main() {
  group('parseRmToSen', () {
    test('valid prices become integer sen', () {
      expect(parseRmToSen('8.5'), 850);
      expect(parseRmToSen('8.50'), 850);
      expect(parseRmToSen('0.1'), 10);
      expect(parseRmToSen('1000'), 100000);
      expect(parseRmToSen('8'), 800);
      expect(parseRmToSen(' 8.50 '), 850);
      expect(parseRmToSen('.5'), 50);
    });

    test('bad input is null', () {
      for (final bad in ['', 'abc', '1.234', '-1', '8.', '1,000', ' ', '.']) {
        expect(parseRmToSen(bad), isNull, reason: '"$bad"');
      }
    });

    test('absurdly long input is null, not a crash', () {
      expect(parseRmToSen('9' * 30), isNull);
    });

    test('formatSenInput round-trips', () {
      expect(formatSenInput(850), '8.50');
      expect(formatSenInput(10), '0.10');
      expect(formatSenInput(100000), '1000.00');
      expect(parseRmToSen(formatSenInput(1905)), 1905);
    });

    test('priceInRange is RM 0.10 to RM 1000.00', () {
      expect(priceInRange(9), isFalse);
      expect(priceInRange(10), isTrue);
      expect(priceInRange(100000), isTrue);
      expect(priceInRange(100001), isFalse);
    });
  });

  group('tag rules', () {
    test('normaliseTag trims, collapses spaces, lowercases', () {
      expect(normaliseTag('  Spicy   Hot '), 'spicy hot');
    });

    test('isValidTag: 2 to 24 chars of letters, digits, single spaces', () {
      expect(isValidTag('rice'), isTrue);
      expect(isValidTag('no 1 pick'), isTrue);
      expect(isValidTag('a'), isFalse);
      expect(isValidTag('a' * 24), isTrue);
      expect(isValidTag('a' * 25), isFalse);
      expect(isValidTag('spicy!'), isFalse);
      expect(isValidTag('Spicy'), isFalse); // not normalised yet
      expect(isValidTag('two  spaces'), isFalse);
    });

    test('at most 5 tags', () => expect(maxTags, 5));
  });

  group('FoodValidators', () {
    test('name 2..80 after trim', () {
      expect(FoodValidators.name(' a '), isNotNull);
      expect(FoodValidators.name('ab'), isNull);
      expect(FoodValidators.name('a' * 80), isNull);
      expect(FoodValidators.name('a' * 81), isNotNull);
    });

    test('price: unreadable and out of range both fail', () {
      expect(FoodValidators.price('abc'), isNotNull);
      expect(FoodValidators.price('0.09'), isNotNull);
      expect(FoodValidators.price('1000.01'), isNotNull);
      expect(FoodValidators.price('0.10'), isNull);
      expect(FoodValidators.price('1000'), isNull);
    });

    test('stock 0..9999 whole numbers', () {
      expect(FoodValidators.stock(''), isNotNull);
      expect(FoodValidators.stock('-1'), isNotNull);
      expect(FoodValidators.stock('10000'), isNotNull);
      expect(FoodValidators.stock('0'), isNull);
      expect(FoodValidators.stock('9999'), isNull);
    });

    test('description at most 500', () {
      expect(FoodValidators.description('a' * 500), isNull);
      expect(FoodValidators.description('a' * 501), isNotNull);
    });
  });

  group('saveFood', () {
    FoodDraft draft({XFile? image, bool remove = false}) => FoodDraft(
      name: ' Teh ',
      description: '',
      priceSen: 250,
      stock: 3,
      isActive: true,
      tags: const ['rice'],
      image: image,
      removeImage: remove,
    );

    test('create sends int price_sen and trimmed name', () async {
      final repo = FakePartnerMenuRepo();
      final r = await saveFood(repo, draft: draft());
      expect(r, isA<FoodSaved>());
      final body = repo.created.single;
      expect(body['price_sen'], isA<int>());
      expect(body['price_sen'], 250);
      expect(body['name'], 'Teh');
      expect(body['stock'], isA<int>());
      expect(body['tags'], ['rice']);
    });

    test('new food: create first, then upload with the returned id', () async {
      final repo = FakePartnerMenuRepo();
      final r = await saveFood(repo, draft: draft(image: pickedPhoto));
      expect(r, isA<FoodSaved>());
      expect(repo.order, ['create', 'upload 101']);
      expect(repo.uploads.single.filename, 'food.jpg');
    });

    test('existing food: patches, never creates', () async {
      final repo = FakePartnerMenuRepo([food(id: 7)]);
      final r = await saveFood(repo, draft: draft(), id: 7, hadImage: true);
      expect(r, isA<FoodSaved>());
      expect(repo.created, isEmpty);
      expect(repo.updates.single.id, 7);
    });

    test('upload failure after create is FoodSavedNoPhoto with the id', () async {
      final repo = FakePartnerMenuRepo()
        ..onUpload = (_, _, _) async => throw const ApiNetworkException();
      final r = await saveFood(repo, draft: draft(image: pickedPhoto));
      expect(r, isA<FoodSavedNoPhoto>());
      expect((r as FoodSavedNoPhoto).food.id, 101);
    });

    test('create failure is FoodSaveFailed and nothing is uploaded', () async {
      final repo = FakePartnerMenuRepo()
        ..onCreate = (_) async => throw const ApiNetworkException();
      final r = await saveFood(repo, draft: draft(image: pickedPhoto));
      expect(r, isA<FoodSaveFailed>());
      expect(repo.uploads, isEmpty);
    });

    test('removeImage only calls DELETE when the food had an image', () async {
      var removed = 0;
      final repo = FakePartnerMenuRepo([food(id: 7)])
        ..onRemoveImage = (id) async {
          removed++;
          return food(id: id);
        };
      await saveFood(repo, draft: draft(remove: true), id: 7);
      expect(removed, 0);
      await saveFood(repo, draft: draft(remove: true), id: 7, hadImage: true);
      expect(removed, 1);
    });
  });
}

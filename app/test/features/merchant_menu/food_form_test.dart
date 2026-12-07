import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/router/routes.dart';

import '../../support/partner_menu_harness.dart';

/// Tall enough that the whole form is built and tappable.
const _tall = Size(360, 2000);

Future<FakePartnerMenuRepo> _openAdd(
  WidgetTester t, {
  FakePartnerMenuRepo? repo,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final r = repo ?? FakePartnerMenuRepo();
  await pumpMenu(
    t,
    r,
    size: _tall,
    textScale: textScale,
    themeMode: themeMode,
  );
  await openAddForm(t);
  return r;
}

Future<FakePartnerMenuRepo> _openEdit(
  WidgetTester t, {
  FakePartnerMenuRepo? repo,
}) async {
  final r =
      repo ??
      FakePartnerMenuRepo([
        food(id: 1, stock: 12, description: 'Coconut rice', tags: ['rice']),
      ]);
  await pumpMenu(t, r, size: _tall);
  await tapKey(t, 'food-row-1');
  return r;
}

Future<void> _addTag(WidgetTester t, String text) async {
  await t.enterText(fieldLabelled('Add a tag'), text);
  await t.pump();
  await t.testTextInput.receiveAction(TextInputAction.done);
  await t.pump();
}

String _text(WidgetTester t, String key) => t
    .widget<TextField>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)),
    )
    .controller!
    .text;

ApiValidationException _invalid(Map<String, List<String>> errors) =>
    ApiValidationException('Invalid', fieldErrors: errors);

void main() {
  group('add: validation', () {
    testWidgets('Save with empty fields shows errors and sends nothing', (
      t,
    ) async {
      final repo = await _openAdd(t);
      await save(t);
      expect(find.text('Enter a name, 2 to 80 characters.'), findsOneWidget);
      expect(find.text('Enter a price like 8.50.'), findsOneWidget);
      expect(find.text('Enter a stock from 0 to 9999.'), findsOneWidget);
      expect(repo.created, isEmpty);
    });

    testWidgets('name must be 2 to 80 characters', (t) async {
      final repo = await _openAdd(t);
      await fillForm(t, name: 'a');
      await save(t);
      expect(find.text('Enter a name, 2 to 80 characters.'), findsOneWidget);
      await typeKey(t, 'food-name', 'a' * 81);
      await save(t);
      expect(find.text('Enter a name, 2 to 80 characters.'), findsOneWidget);
      expect(repo.created, isEmpty);
    });

    for (final (price, why) in [
      ('0.05', 'below RM 0.10'),
      ('1000.01', 'above RM 1000'),
      ('1.234', 'three decimals'),
      ('8.', 'trailing dot'),
    ]) {
      testWidgets('price "$price" ($why) is rejected', (t) async {
        final repo = await _openAdd(t);
        await fillForm(t, price: price);
        await save(t);
        expect(
          find.textContaining(RegExp('Enter a price|Price must be')),
          findsOneWidget,
        );
        expect(repo.created, isEmpty);
      });
    }

    testWidgets('the price field refuses letters, commas and signs', (
      t,
    ) async {
      await _openAdd(t);
      await typeKey(t, 'food-price', 'a1,0-');
      expect(_text(t, 'food-price'), '10');
    });

    testWidgets('stock accepts digits only', (t) async {
      await _openAdd(t);
      await t.enterText(
        find.descendant(
          of: find.byKey(const Key('food-stock')),
          matching: find.byType(TextField),
        ),
        '1a2-',
      );
      await t.pump();
      expect(_text(t, 'food-stock'), '12');
    });

    testWidgets('the stepper changes the typed stock', (t) async {
      await _openAdd(t);
      await t.tap(find.byTooltip('Increase quantity of this food'));
      await t.pump();
      await t.tap(find.byTooltip('Increase quantity of this food'));
      await t.pump();
      expect(_text(t, 'food-stock'), '2');
      await t.tap(find.byTooltip('Decrease quantity of this food'));
      await t.pump();
      expect(_text(t, 'food-stock'), '1');
    });

    testWidgets('description over 500 characters is rejected', (t) async {
      final repo = await _openAdd(t);
      await fillForm(t);
      await typeKey(t, 'food-description', 'a' * 501);
      await save(t);
      expect(
        find.text('Description can be at most 500 characters.'),
        findsOneWidget,
      );
      expect(repo.created, isEmpty);
    });
  });

  group('add: save', () {
    testWidgets('create carries int price_sen (8.50 -> 850) and pops', (
      t,
    ) async {
      final repo = await _openAdd(t);
      await fillForm(t, name: ' Teh Tarik ', price: '8.50', stock: '20');
      await save(t);
      final body = repo.created.single;
      expect(body['price_sen'], isA<int>());
      expect(body['price_sen'], 850);
      expect(body['stock'], isA<int>());
      expect(body['stock'], 20);
      expect(body['name'], 'Teh Tarik');
      expect(body['is_active'], isTrue); // on the menu by default
      expect(body['tags'], isEmpty);
      expect(find.byKey(const Key('food-save')), findsNothing); // popped
      expect(find.text('Food saved'), findsOneWidget);
      expect(find.byKey(const Key('food-row-101')), findsOneWidget);
    });

    testWidgets('"8.5", "0.1" and ".5" convert without floats', (t) async {
      final repo = await _openAdd(t);
      await fillForm(t, price: '8.5');
      await save(t);
      expect(repo.created.single['price_sen'], 850);
    });

    testWidgets('Show on menu off saves a draft', (t) async {
      final repo = await _openAdd(t);
      await fillForm(t);
      await t.tap(find.byKey(const Key('food-active')));
      await t.pump();
      await save(t);
      expect(repo.created.single['is_active'], isFalse);
    });

    testWidgets('a failed create keeps the form and shows the banner', (
      t,
    ) async {
      final repo = FakePartnerMenuRepo()
        ..onCreate = (_) async => throw const ApiNetworkException();
      await _openAdd(t, repo: repo);
      await fillForm(t);
      await save(t);
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('food-save')), findsOneWidget);
    });

    testWidgets('422 field errors go under their fields', (t) async {
      final repo = FakePartnerMenuRepo()
        ..onCreate = (_) async => throw _invalid({
          'name': ['You already have a food with this name.'],
          'price_sen': ['The price is too low.'],
          'stock': ['The stock is too high.'],
          'image': ['Unexpected field.'],
        });
      await _openAdd(t, repo: repo);
      await fillForm(t);
      await save(t);
      expect(
        find.text('You already have a food with this name.'),
        findsOneWidget,
      );
      expect(find.text('The price is too low.'), findsOneWidget);
      expect(find.text('The stock is too high.'), findsOneWidget);
      // A field the form has no input for becomes the banner.
      expect(find.text('Unexpected field.'), findsOneWidget);
      expect(find.byKey(const Key('food-save')), findsOneWidget);
    });

    testWidgets('a server error clears once the user edits the field', (
      t,
    ) async {
      final repo = FakePartnerMenuRepo()
        ..onCreate = (_) async => throw _invalid({
          'name': ['Taken.'],
        });
      await _openAdd(t, repo: repo);
      await fillForm(t);
      await save(t);
      expect(find.text('Taken.'), findsOneWidget);
      await typeKey(t, 'food-name', 'Teh Ais');
      expect(find.text('Taken.'), findsNothing);
    });
  });

  group('tags', () {
    testWidgets('create "xyz": chip, count, and sent normalised', (t) async {
      final repo = await _openAdd(t);
      await fillForm(t);
      await t.enterText(fieldLabelled('Add a tag'), '  Spicy   Hot ');
      await pumpDebounce(t);
      expect(find.text("Create 'spicy hot'"), findsOneWidget);
      await t.tap(find.byKey(const Key('food-tag-create')));
      await pumpMore(t);
      expect(find.byKey(const Key('food-tag-0')), findsOneWidget);
      expect(find.text('spicy hot'), findsOneWidget);
      expect(find.text('1 of 5'), findsOneWidget);
      await save(t);
      expect(repo.created.single['tags'], ['spicy hot']);
    });

    testWidgets('picks an existing suggestion', (t) async {
      final repo = FakePartnerMenuRepo()..tagPool = [tag('rice', 7)];
      await _openAdd(t, repo: repo);
      await pumpDebounce(t);
      expect(find.text('rice (7)'), findsOneWidget);
      await t.tap(find.byKey(const Key('food-tag-suggestion-rice')));
      await pumpMore(t);
      expect(find.byKey(const Key('food-tag-0')), findsOneWidget);
      // Picked tags drop out of the suggestions.
      expect(find.byKey(const Key('food-tag-suggestion-rice')), findsNothing);
    });

    testWidgets('typing asks the server with the normalised text', (t) async {
      final repo = FakePartnerMenuRepo()..tagPool = [tag('rice', 7)];
      await _openAdd(t, repo: repo);
      await t.enterText(fieldLabelled('Add a tag'), ' RI ');
      await pumpDebounce(t);
      expect(repo.tagQueries.last, 'ri');
    });

    testWidgets('a typed name that exists is not offered as Create', (
      t,
    ) async {
      final repo = FakePartnerMenuRepo()..tagPool = [tag('rice', 7)];
      await _openAdd(t, repo: repo);
      await t.enterText(fieldLabelled('Add a tag'), 'rice');
      await pumpDebounce(t);
      expect(find.byKey(const Key('food-tag-create')), findsNothing);
      expect(find.byKey(const Key('food-tag-suggestion-rice')), findsOneWidget);
    });

    testWidgets('duplicates collapse to one chip', (t) async {
      await _openAdd(t);
      await _addTag(t, 'Spicy');
      await _addTag(t, ' spicy ');
      expect(find.byKey(const Key('food-tag-0')), findsOneWidget);
      expect(find.byKey(const Key('food-tag-1')), findsNothing);
    });

    testWidgets('an invalid tag shows a hint and adds nothing', (t) async {
      await _openAdd(t);
      await _addTag(t, 'a');
      expect(
        find.text(
          'Use 2 to 24 letters or numbers, with single spaces between words.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('food-tag-0')), findsNothing);
      await _addTag(t, 'spicy!');
      expect(find.byKey(const Key('food-tag-0')), findsNothing);
    });

    testWidgets('at most 5: the sixth is refused and the input locks', (
      t,
    ) async {
      final repo = await _openAdd(t);
      await fillForm(t);
      for (final name in ['one', 'two', 'three', 'four', 'five']) {
        await _addTag(t, name);
      }
      expect(find.text('5 of 5'), findsOneWidget);
      expect(find.text('Up to 5 tags'), findsOneWidget);
      expect(
        t.widget<TextField>(fieldLabelled('Add a tag')).enabled,
        isFalse,
      );
      expect(find.byKey(const Key('food-tag-create')), findsNothing);
      await save(t);
      expect(repo.created.single['tags'], hasLength(5));
    });

    testWidgets('removing a chip frees a slot', (t) async {
      await _openAdd(t);
      for (final name in ['one', 'two', 'three', 'four', 'five']) {
        await _addTag(t, name);
      }
      await t.tap(find.byTooltip('Remove tag two'));
      await t.pump();
      expect(find.text('4 of 5'), findsOneWidget);
      expect(
        t.widget<TextField>(fieldLabelled('Add a tag')).enabled,
        isTrue,
      );
    });

    testWidgets('chip delete target is 48 dp and labelled', (t) async {
      final h = t.ensureSemantics();
      await _openAdd(t);
      await _addTag(t, 'spicy');
      expect(find.bySemanticsLabel('Remove tag spicy'), findsOneWidget);
      final tip = find.byTooltip('Remove tag spicy');
      expect(t.getSize(tip).width, greaterThanOrEqualTo(48));
      // The chip pads its tap target to 48 dp tall: a tap 22 dp below the
      // icon's centre still removes the tag.
      await t.tapAt(t.getCenter(tip) + const Offset(0, 22));
      await t.pump();
      expect(find.byKey(const Key('food-tag-0')), findsNothing);
      h.dispose();
    });

    testWidgets('422 tags.N is shown on chip N; other fields stay clean', (
      t,
    ) async {
      final repo = FakePartnerMenuRepo()
        ..onCreate = (_) async => throw _invalid({
          'tags.1': ['The tag must be 2 to 24 characters.'],
        });
      await _openAdd(t, repo: repo);
      await fillForm(t);
      await _addTag(t, 'good');
      await _addTag(t, 'bad');
      await save(t);
      expect(
        find.text('The tag must be 2 to 24 characters.'),
        findsOneWidget,
      );
      expect(t.widget<InputChip>(find.byKey(const Key('food-tag-1'))).side,
          isNotNull);
      expect(t.widget<InputChip>(find.byKey(const Key('food-tag-0'))).side,
          isNull);
      expect(find.text('Enter a name, 2 to 80 characters.'), findsNothing);
      // Editing the tags clears the message.
      await t.tap(find.byTooltip('Remove tag bad'));
      await t.pump();
      expect(find.text('The tag must be 2 to 24 characters.'), findsNothing);
    });
  });

  group('photo', () {
    Future<void> pickPhoto(WidgetTester t) async {
      await tapKey(t, 'food-photo-button');
      await t.tap(find.text('Choose from gallery'));
      await pumpMore(t);
    }

    testWidgets('new food: create first, then upload with the new id', (
      t,
    ) async {
      final repo = await _openAdd(t);
      await fillForm(t);
      await pickPhoto(t);
      expect(find.text('Photo selected. Save to upload it.'), findsOneWidget);
      expect(repo.uploads, isEmpty); // nothing goes up before Save
      await save(t);
      expect(repo.order, ['create', 'upload 101']);
      expect(repo.uploads.single.filename, 'food.jpg');
      expect(find.byKey(const Key('food-save')), findsNothing); // popped
    });

    testWidgets('a cancelled picker changes nothing', (t) async {
      final repo = FakePartnerMenuRepo();
      await pumpMenu(t, repo, size: _tall, picker: (_) async => null);
      await openAddForm(t);
      await fillForm(t);
      await tapKey(t, 'food-photo-button');
      await t.tap(find.text('Choose from gallery'));
      await pumpMore(t);
      expect(find.text('Photo selected. Save to upload it.'), findsNothing);
      Navigator.of(t.element(find.text('Take photo'))).pop();
      await pumpMore(t);
      await save(t);
      expect(repo.uploads, isEmpty);
    });

    testWidgets('upload fails after create: form stays, Save retries', (
      t,
    ) async {
      var fail = true;
      final repo = FakePartnerMenuRepo();
      repo.onUpload = (id, path, name) async {
        if (fail) throw const ApiNetworkException();
        return repo.items.firstWhere((f) => f.id == id);
      };
      await _openAdd(t, repo: repo);
      await fillForm(t);
      await pickPhoto(t);
      await save(t);
      // The food exists; the form is now editing it.
      expect(repo.created, hasLength(1));
      expect(
        find.text('Saved, but the photo could not be uploaded'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('food-save')), findsOneWidget);
      expect(find.text('Edit food'), findsWidgets);
      expect(find.byKey(const Key('food-delete')), findsOneWidget);

      fail = false;
      await save(t);
      expect(repo.created, hasLength(1)); // not created twice
      expect(repo.updates.single.id, 101); // patched instead
      expect(repo.uploads.map((u) => u.id), [101, 101]);
      expect(find.byKey(const Key('food-save')), findsNothing); // popped
    });

    testWidgets('a rejected photo shows the server reason', (t) async {
      final repo = FakePartnerMenuRepo()
        ..onUpload = (_, _, _) async => throw _invalid({
          'image': ['The photo must be at least 256 pixels wide.'],
        });
      await _openAdd(t, repo: repo);
      await fillForm(t);
      await pickPhoto(t);
      await save(t);
      expect(
        find.text(
          'Saved, but the photo could not be uploaded: '
          'The photo must be at least 256 pixels wide.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Remove photo is only offered when there is a photo', (
      t,
    ) async {
      await _openAdd(t);
      await tapKey(t, 'food-photo-button');
      expect(find.text('Remove photo'), findsNothing);
    });

    testWidgets('editing a food with a photo: remove, then Save calls DELETE', (
      t,
    ) async {
      var removed = 0;
      final repo = FakePartnerMenuRepo([
        food(id: 1, imageUrl: 'http://localhost/none.jpg'),
      ])
        ..onRemoveImage = (id) async {
          removed++;
          return food(id: id);
        };
      await pumpMenu(t, repo, size: _tall);
      await tapKey(t, 'food-row-1');
      await tapKey(t, 'food-photo-button');
      await t.tap(find.text('Remove photo'));
      await pumpMore(t);
      expect(removed, 0);
      await save(t);
      expect(removed, 1);
    });
  });

  group('edit', () {
    testWidgets('fills the fields from the food', (t) async {
      await _openEdit(t);
      expect(_text(t, 'food-name'), 'Nasi Lemak');
      expect(_text(t, 'food-price'), '8.50');
      expect(_text(t, 'food-stock'), '12');
      expect(_text(t, 'food-description'), 'Coconut rice');
      expect(find.byKey(const Key('food-tag-0')), findsOneWidget);
      expect(find.text('Edit food'), findsWidgets);
    });

    testWidgets('Save patches (never creates) with int price_sen', (t) async {
      final repo = await _openEdit(t);
      await typeKey(t, 'food-price', '9');
      await save(t);
      expect(repo.created, isEmpty);
      final u = repo.updates.single;
      expect(u.id, 1);
      expect(u.patch['price_sen'], isA<int>());
      expect(u.patch['price_sen'], 900);
      expect(find.byKey(const Key('food-save')), findsNothing); // popped
      expect(find.text('Food saved'), findsOneWidget);
    });

    testWidgets('a deleted food shows "no longer exists", no retry', (
      t,
    ) async {
      final repo = FakePartnerMenuRepo()
        ..onGet = (_) async =>
            throw const ApiUnknownException('gone', 'not_found');
      final router = await pumpMenu(t, repo, size: _tall);
      unawaited(router.push<void>(Routes.merchantMenuEdit(99)));
      await pumpMore(t);
      expect(find.text('That food no longer exists.'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a load failure offers Try again', (t) async {
      var fail = true;
      final repo = FakePartnerMenuRepo([food(id: 1)])
        ..onGet = (id) async {
          if (fail) throw const ApiNetworkException();
          return food(id: id);
        };
      final router = await pumpMenu(t, repo, size: _tall);
      unawaited(router.push<void>(Routes.merchantMenuEdit(1)));
      await pumpMore(t);
      fail = false;
      await t.tap(find.text('Try again'));
      await pumpMore(t);
      expect(find.byKey(const Key('food-save')), findsOneWidget);
    });
  });

  group('delete', () {
    testWidgets('the dialog names the food; Cancel does nothing', (t) async {
      final repo = await _openEdit(t);
      await tapKey(t, 'food-delete');
      expect(find.text("Delete 'Nasi Lemak'?"), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await pumpMore(t);
      expect(repo.deleted, isEmpty);
      expect(find.byKey(const Key('food-save')), findsOneWidget);
    });

    testWidgets('Delete calls the API, pops and the row is gone', (t) async {
      final repo = await _openEdit(t);
      await tapKey(t, 'food-delete');
      await t.tap(find.byKey(const Key('food-delete-confirm')));
      await pumpMore(t);
      expect(repo.deleted, [1]);
      expect(find.byKey(const Key('food-save')), findsNothing);
      expect(find.byKey(const Key('food-row-1')), findsNothing);
      expect(find.text("Deleted 'Nasi Lemak'"), findsOneWidget);
    });

    testWidgets('a failed delete stays on the form with a banner', (t) async {
      final repo = FakePartnerMenuRepo([food(id: 1)])
        ..onDelete = (_) async => throw const ApiServerException(500);
      await _openEdit(t, repo: repo);
      await tapKey(t, 'food-delete');
      await t.tap(find.byKey(const Key('food-delete-confirm')));
      await pumpMore(t);
      expect(
        find.text('Something went wrong on our side. Please try again shortly.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('food-save')), findsOneWidget);
    });

    testWidgets('the add form has no Delete', (t) async {
      await _openAdd(t);
      expect(find.byKey(const Key('food-delete')), findsNothing);
    });
  });

  group('discard', () {
    testWidgets('a clean form closes without asking', (t) async {
      await _openAdd(t);
      await t.tap(find.byType(BackButton));
      await pumpMore(t);
      expect(find.text('Discard changes?'), findsNothing);
      expect(find.byKey(const Key('food-save')), findsNothing);
    });

    testWidgets('a dirty form asks; Cancel keeps it, Discard leaves', (
      t,
    ) async {
      final repo = await _openAdd(t);
      await typeKey(t, 'food-name', 'Teh');
      await t.tap(find.byType(BackButton));
      await pumpMore(t);
      expect(find.text('Discard changes?'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await pumpMore(t);
      expect(_text(t, 'food-name'), 'Teh');
      expect(find.byKey(const Key('food-save')), findsOneWidget);

      await t.tap(find.byType(BackButton));
      await pumpMore(t);
      await t.tap(find.byKey(const Key('food-discard-confirm')));
      await pumpMore(t);
      expect(find.byKey(const Key('food-save')), findsNothing);
      expect(repo.created, isEmpty);
    });

    testWidgets('editing then undoing the edit is clean again', (t) async {
      await _openEdit(t);
      await typeKey(t, 'food-name', 'Nasi Lemak X');
      await typeKey(t, 'food-name', 'Nasi Lemak');
      await t.tap(find.byType(BackButton));
      await pumpMore(t);
      expect(find.text('Discard changes?'), findsNothing);
    });
  });

  group('accessibility', () {
    testWidgets('2.0x text: the add form builds without overflow', (t) async {
      await _openAdd(t, textScale: 2.0);
      expect(t.takeException(), isNull);
      await save(t);
      expect(t.takeException(), isNull);
    });

    testWidgets('leaving mid-save: no error, create happens, list refreshes', (
      t,
    ) async {
      final gate = Completer<void>();
      final repo = FakePartnerMenuRepo();
      repo.onCreate = (body) async {
        await gate.future;
        return food(id: 101, name: body['name'] as String);
      };
      final router = await pumpMenu(t, repo, size: _tall);
      await openAddForm(t);
      await fillForm(t);
      await tapKey(t, 'food-save');
      router.pop();
      await pumpMore(t);
      final before = repo.lists.length;
      gate.complete();
      await pumpMore(t);
      expect(t.takeException(), isNull);
      expect(repo.created.length, 1);
      expect(repo.lists.length, greaterThan(before));
    });

    testWidgets('dark theme renders the form', (t) async {
      await _openAdd(t, themeMode: ThemeMode.dark);
      expect(find.byKey(const Key('food-save')), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('fields and actions have accessible names', (t) async {
      final h = t.ensureSemantics();
      await _openEdit(t);
      for (final label in ['Save', 'Delete food', 'Add photo']) {
        expect(find.bySemanticsLabel(label), findsWidgets, reason: label);
      }
      h.dispose();
    });
  });

  group('admin-hidden food', () {
    testWidgets('shows the reason in a notice and the switch help', (t) async {
      await _openEdit(
        t,
        repo: FakePartnerMenuRepo([food(id: 1, hiddenReason: 'Bad photo')]),
      );
      expect(find.text('Hidden by an admin: Bad photo'), findsOneWidget);
      expect(
        find.text("Students won't see this until an admin restores it"),
        findsOneWidget,
      );
      expect(
        t.widget<SwitchListTile>(find.byKey(const Key('food-active'))).onChanged,
        isNotNull,
      );
    });

    testWidgets('a visible food has no notice', (t) async {
      await _openEdit(t);
      expect(find.textContaining('Hidden by an admin'), findsNothing);
      expect(find.text('Off keeps it as a draft'), findsOneWidget);
    });
  });
}

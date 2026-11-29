import 'dart:convert';

import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_app_first/my/models/item_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/shared_preferences.dart';

Future<void> _seedStorageItems(
  SharedPreferencesAsync prefs,
  List<Map<String, Object>> items,
) async {
  await prefs.setString(
    'storageItems',
    jsonEncode(items),
  );
}

StorageRepository _createRepository(SharedPreferencesAsync prefs) =>
    StorageRepository(
      localStorage: LocalStorage(
        key: 'storageItems',
        prefs: prefs,
      ),
    );

void main() {
  group('StorageRepository', () {
    late SharedPreferencesAsync prefs;
    late StorageRepository repository;

    setUp(() {
      prefs = MockSharedPreferencesAsync();
      repository = _createRepository(prefs);
    });

    tearDown(() {
      repository.dispose();
    });

    test('getAllItems returns empty when preferences are empty', () async {
      expect(await repository.getItems(itemIds: ['missing']), isEmpty);
      expect(await repository.getItems(), isEmpty);
    });

    test('getAllItems loads items from shared preferences', () async {
      await _seedStorageItems(prefs, [
        {'id': 'id-a', 'name': 'A'},
        {'id': 'id-b', 'name': 'B'},
      ]);

      expect((await repository.getItems()).map((i) => i.name), ['A', 'B']);
      expect((await repository.getItems(itemIds: ['id-a'])).single.name, 'A');
      expect((await repository.getItems(itemIds: ['id-b'])).single.name, 'B');
    });

    test('getAllItems restores items after createItem persists them', () async {
      await repository.createItem('A');
      await repository.createItem('B');

      repository.dispose();
      repository = _createRepository(prefs);

      final items = await repository.getItems();
      expect(items.map((i) => i.name), ['A', 'B']);
      expect(items.map((i) => i.id).toSet(), hasLength(2));

      final created = await repository.createItem('C');
      expect(created.map((i) => i.name), ['A', 'B', 'C']);
      expect(created.last.id, isNot(anyOf(items[0].id, items[1].id)));
    });

    test('createItem adds an item, persists, and returns the list', () async {
      await repository.createItem('A');
      final items = await repository.createItem('B');

      expect(items.map((i) => i.name), ['A', 'B']);
      expect((await repository.getItems()).map((i) => i.name), ['A', 'B']);
    });

    test('createItem assigns unique ulid ids', () async {
      await repository.createItem('A');
      final items = await repository.createItem('B');

      expect(items[0].id, isNot(items[1].id));
      expect(items[0].id, isNotEmpty);
      expect(items[1].id, isNotEmpty);
    });

    test('removeItem removes only the item with the given id', () async {
      await repository.createItem('A');
      await repository.createItem('B');
      final items = await repository.getItems();
      final idA = items[0];
      final idB = items[1];

      await repository.removeItem(idA);
      final remaining = await repository.removeItem(
        Item(id: 'missing', name: 'missing'),
      );

      expect(await repository.getItems(itemIds: [idA.id]), isEmpty);
      expect(remaining.single.id, idB.id);
      expect(remaining.single.name, 'B');
    });

    test('getItems returns the item with the given id', () async {
      await repository.createItem('A');
      await repository.createItem('B');
      final idB = (await repository.getItems())[1].id;

      final item = (await repository.getItems(itemIds: [idB])).single;

      expect(item.id, idB);
      expect(item.name, 'B');
    });

    test(
      'getItems returns empty when there is no item with the given id',
      () async {
        await repository.createItem('A');

        expect(await repository.getItems(itemIds: ['missing']), isEmpty);
      },
    );

    test('createItem and removeItem return a copy of the items', () async {
      final created = await repository.createItem('A')
        ..removeAt(0);
      final id = (await repository.getItems()).single.id;

      expect(created, isEmpty);
      expect((await repository.getItems(itemIds: [id])).single.name, 'A');
    });

    test('deletedItems emits the removed item', () async {
      await repository.createItem('A');
      await repository.createItem('B');
      final idA = (await repository.getItems()).first;

      final expectation = expectLater(
        repository.deletedItems,
        emits(
          predicate<Item>((item) => item.id == idA.id && item.name == 'A'),
        ),
      );
      await repository.removeItem(idA);

      await expectation;
    });

    test('deletedItems emits when the id is missing', () async {
      await repository.createItem('A');

      final events = <Item>[];
      final subscription = repository.deletedItems.listen(events.add);

      await repository.removeItem(Item(id: 'missing', name: 'missing'));
      await Future<void>.delayed(Duration.zero);

      expect(events, [Item(id: 'missing', name: 'missing')]);
      await subscription.cancel();
    });

  });
}

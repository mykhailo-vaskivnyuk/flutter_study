import 'dart:convert';

import 'package:flutter_app_first/my/data/cart_repository.dart';
import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/shared_preferences.dart';

CartRepository _createRepository(SharedPreferencesAsync prefs) =>
    CartRepository(
      localStorage: LocalStorage(
        key: 'cartItems',
        prefs: prefs,
      ),
    );

void main() {
  group('CartRepository', () {
    late SharedPreferencesAsync prefs;
    late CartRepository repository;

    setUp(() {
      prefs = MockSharedPreferencesAsync();
      repository = _createRepository(prefs);
    });

    test('getAllItems returns empty when preferences are empty', () async {
      expect(await repository.getItems(), isEmpty);
    });

    test('getAllItems loads ids from shared preferences', () async {
      await prefs.setString(
        'cartItems',
        jsonEncode(['id-a', 'id-b']),
      );

      expect(await repository.getItems(), ['id-a', 'id-b']);
    });

    test('addItem adds an id only once and persists', () async {
      await repository.addItem('id-1');
      final items = await repository.addItem('id-1');

      expect(items, ['id-1']);

      repository = _createRepository(prefs);

      expect(await repository.getItems(), ['id-1']);
    });

    test('removeItem removes the id and persists', () async {
      await repository.addItem('id-1');
      await repository.addItem('id-2');
      final items = await repository.removeItem('id-1');

      expect(items, ['id-2']);

      repository = _createRepository(prefs);

      expect(await repository.getItems(), ['id-2']);
    });

    test('addItem and removeItem return a copy of the items', () async {
      final added = await repository.addItem('id-1')
        ..removeAt(0);

      expect(added, isEmpty);
      expect(await repository.getItems(), ['id-1']);
    });
  });
}

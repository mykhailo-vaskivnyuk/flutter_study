import 'dart:async';

import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_app_first/my/models/item_model.dart';
import 'package:ulid/ulid.dart';

class StorageRepository {
  StorageRepository({required this._localStorage});

  Future<void>? _initialized;
  List<Item> _items = [];
  final LocalStorage _localStorage;

  final _deletedItemsController = StreamController<Item>.broadcast();
  Stream<Item> get deletedItems => _deletedItemsController.stream;

  Future<void> _load() async {
    final json = await _localStorage.getData() as List?;
    _items = (json ?? [])
        .map((item) => Item.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Item>> _persist(List<Item> items) async {
    final json = items.map((item) => item.toJson()).toList();
    await _localStorage.saveData(json);
    _items = items;
    return List.from(_items);
  }

  Future<List<Item>> getItems({List<String>? itemIds}) async {
    await (_initialized ??= _load());

    if (itemIds == null) {
      return List.from(_items);
    }

    return _items.where((item) => itemIds.contains(item.id)).toList();
  }

  Future<List<Item>> createItem(String name) async {
    final item = Item(name: name, id: Ulid().toString());
    final items = await getItems()
      ..add(item);

    return _persist(items);
  }

  Future<List<Item>> removeItem(Item item) async {
    final items = await getItems()
      ..remove(item);

    await _persist(items);
    _deletedItemsController.add(item);

    return items;
  }

  void dispose() {
    _deletedItemsController.close();
  }
}

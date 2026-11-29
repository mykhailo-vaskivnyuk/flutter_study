import 'package:flutter_app_first/my/data/local_storage.dart';

class CartRepository {
  CartRepository({required this._localStorage});

  Future<void>? _initialized;
  List<String> _items = [];
  final LocalStorage _localStorage;

  Future<void> _load() async {
    final items = await _localStorage.getData() as List?;
    _items = (items ?? []).map((id) => id as String).toList();
  }

  Future<List<String>> _persist(List<String> items) async {
    await _localStorage.saveData(items);
    _items = items;
    return List.from(_items);
  }

  Future<List<String>> getItems() async {
    await (_initialized ??= _load());
    return List.from(_items);
  }

  Future<List<String>> addItem(String id) async {
    final items = await getItems();

    if (_items.contains(id)) {
      return items;
    }

    return _persist(items..add(id));
  }

  Future<List<String>> removeItem(String id) async {
    final items = await getItems()
      ..remove(id);

    return _persist(items);
  }
}

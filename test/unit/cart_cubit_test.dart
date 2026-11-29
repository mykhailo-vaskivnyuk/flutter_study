import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/data/cart_repository.dart';
import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/shared_preferences.dart';

void main() {
  group('CartCubit', () {
    late StorageRepository storageRepository;
    late CartCubit cubit;

    setUp(() async {
      final prefs = MockSharedPreferencesAsync();
      storageRepository = StorageRepository(
        localStorage: LocalStorage(
          key: 'storageItems',
          prefs: prefs,
        ),
      );
      cubit = CartCubit(
        storageRepository: storageRepository,
        cartRepository: CartRepository(
          localStorage: LocalStorage(
            key: 'cartItems',
            prefs: prefs,
          ),
        ),
      );
      if (cubit.state is! CartLoaded) {
        await cubit.stream.firstWhere((state) => state is CartLoaded);
      }
    });

    tearDown(() async {
      await cubit.close();
      storageRepository.dispose();
    });

    test('starts empty', () {
      final state = cubit.state as CartLoaded;
      expect(state.itemIds, isEmpty);
      expect(state.items, isEmpty);
    });

    test('addItemId adds an id only once', () async {
      await cubit.addItemId('id-1');
      await cubit.addItemId('id-1');

      expect((cubit.state as CartLoaded).itemIds, ['id-1']);
    });

    test('removeItemId removes the id', () async {
      await cubit.addItemId('id-1');
      await cubit.addItemId('id-2');
      await cubit.removeItemId('id-1');

      expect((cubit.state as CartLoaded).itemIds, ['id-2']);
    });

    test('mutating state.itemIds does not change the repository', () async {
      await cubit.addItemId('id-1');
      (cubit.state as CartLoaded).itemIds.add('id-2');

      await cubit.addItemId('id-3');

      expect((cubit.state as CartLoaded).itemIds, ['id-1', 'id-3']);
    });

    test('removes a cart id when storage deletes that item', () async {
      await storageRepository.createItem('A');
      final item = (await storageRepository.getItems()).single;
      await cubit.addItemId(item.id);

      await storageRepository.removeItem(item);
      await cubit.stream.firstWhere(
        (state) => state is CartLoaded,
      );

      expect(cubit.state, isA<CartLoaded>());
      expect((cubit.state as CartLoaded).itemIds, isEmpty);
    });

    test('updateItems fills items from storage', () async {
      await storageRepository.createItem('A');
      await storageRepository.createItem('B');
      final ids = (await storageRepository.getItems())
          .map((i) => i.id)
          .toList();
      await cubit.addItemId(ids[0]);
      await cubit.addItemId(ids[1]);
      await cubit.updateItems();

      expect(
        (cubit.state as CartLoaded).items.map((i) => i.name),
        ['A', 'B'],
      );
    });
  });
}

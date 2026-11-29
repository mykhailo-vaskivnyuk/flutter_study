import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/data/cart_repository.dart';
import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/shared_preferences.dart';

Matcher _hasItemIds(Object ids) =>
    isA<CartLoaded>().having((s) => s.itemIds, 'itemIds', ids);

Matcher _isLoading() => isA<CartLoading>();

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
      expect(cubit.state, isA<CartLoaded>());
      final state = cubit.state as CartLoaded;
      expect(state.itemIds, isEmpty);
      expect(state.items, isEmpty);
    });

    blocTest<CartCubit, CartState>(
      'addItemId adds an id only once',
      build: () => cubit,
      act: (cubit) async {
        await cubit.addItemId('id-1');
        await cubit.addItemId('id-1');
      },
      expect: () => [
        _isLoading(),
        _hasItemIds(['id-1']),
        _isLoading(),
        _hasItemIds(['id-1']),
      ],
      verify: (cubit) => expect((cubit.state as CartLoaded).itemIds, ['id-1']),
    );

    blocTest<CartCubit, CartState>(
      'removeItemId removes the id',
      build: () => cubit,
      act: (cubit) async {
        await cubit.addItemId('id-1');
        await cubit.addItemId('id-2');
        await cubit.removeItemId('id-1');
      },
      expect: () => [
        _isLoading(),
        _hasItemIds(['id-1']),
        _isLoading(),
        _hasItemIds(['id-1', 'id-2']),
        _isLoading(),
        _hasItemIds(['id-2']),
      ],
    );

    blocTest<CartCubit, CartState>(
      'mutating state.itemIds does not change the repository',
      build: () => cubit,
      act: (cubit) async {
        await cubit.addItemId('id-1');
        (cubit.state as CartLoaded).itemIds.add('id-2');
        await cubit.addItemId('id-3');
      },
      expect: () => [
        _isLoading(),
        // Mutating the emitted state's list in place changes this value.
        _hasItemIds(['id-1', 'id-2']),
        _isLoading(),
        _hasItemIds(['id-1', 'id-3']),
      ],
      verify: (cubit) =>
          expect((cubit.state as CartLoaded).itemIds, ['id-1', 'id-3']),
    );

    blocTest<CartCubit, CartState>(
      'removes a cart id when storage deletes that item',
      build: () => cubit,
      act: (cubit) async {
        await storageRepository.createItem('A');
        final item = (await storageRepository.getItems()).single;
        await cubit.addItemId(item.id);
        await storageRepository.removeItem(item);
        await cubit.stream.firstWhere(
          (state) => state is CartLoaded,
        );
      },
      expect: () => [
        _isLoading(),
        isA<CartLoaded>().having((s) => s.itemIds, 'itemIds', hasLength(1)),
        _isLoading(),
        _hasItemIds(isEmpty),
      ],
    );

    blocTest<CartCubit, CartState>(
      'updateItems fills items from storage',
      build: () => cubit,
      act: (cubit) async {
        await storageRepository.createItem('A');
        await storageRepository.createItem('B');
        final ids = (await storageRepository.getItems())
            .map((i) => i.id)
            .toList();
        await cubit.addItemId(ids[0]);
        await cubit.addItemId(ids[1]);
        await cubit.updateItems();
      },
      expect: () => [
        _isLoading(),
        isA<CartLoaded>().having((s) => s.itemIds, 'itemIds', hasLength(1)),
        _isLoading(),
        isA<CartLoaded>().having((s) => s.itemIds, 'itemIds', hasLength(2)),
        _isLoading(),
        isA<CartLoaded>()
            .having((s) => s.itemIds, 'itemIds', hasLength(2))
            .having(
              (s) => s.items.map((i) => i.name).toList(),
              'items',
              ['A', 'B'],
            ),
      ],
    );
  });
}

import 'package:flutter_app_first/my/cubits/storage_cubit.dart';
import 'package:flutter_app_first/my/cubits/storage_state.dart';
import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/shared_preferences.dart';

void main() {
  group('StorageCubit', () {
    late StorageRepository repository;
    late StorageCubit cubit;

    setUp(() async {
      repository = StorageRepository(
        localStorage: LocalStorage(
          key: 'storageItems',
          prefs: MockSharedPreferencesAsync(),
        ),
      );
      cubit = StorageCubit(storageRepository: repository);
      if (cubit.state is! StorageLoaded) {
        await cubit.stream.firstWhere((state) => state is StorageLoaded);
      }
    });

    tearDown(() async {
      await cubit.close();
      repository.dispose();
    });

    test('starts empty', () {
      expect(cubit.state, isA<StorageLoaded>());
      expect((cubit.state as StorageLoaded).items, isEmpty);
    });

    test('createItem emits a new list with the item', () async {
      final before = cubit.state;

      await cubit.createItem('A');

      expect(before, isA<StorageLoaded>());
      expect((before as StorageLoaded).items, isEmpty);
      expect(cubit.state, isNot(same(before)));
      expect(cubit.state, isA<StorageLoaded>());
      expect((cubit.state as StorageLoaded).items.single.name, 'A');
      expect((cubit.state as StorageLoaded).items.single.id, isNotEmpty);
    });

    test('removeItem emits a list without the item', () async {
      await cubit.createItem('A');
      await cubit.createItem('B');
      final itemA = (cubit.state as StorageLoaded).items.first;
      await cubit.removeItem(itemA);

      final state = cubit.state as StorageLoaded;
      expect(state.items.map((i) => i.name), ['B']);
    });
  });
}

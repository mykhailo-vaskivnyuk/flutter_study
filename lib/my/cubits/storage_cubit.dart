import 'dart:async';
import 'dart:developer';

import 'package:flutter_app_first/my/cubits/storage_state.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_app_first/my/models/item_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StorageCubit extends Cubit<StorageState> {
  StorageCubit({
    required this._storageRepository,
  }) : super(const StorageLoading()) {
    unawaited(_initialize());
  }

  final StorageRepository _storageRepository;

  void _emit(StorageState state) {
    if (!isClosed) {
      emit(state);
    }
  }

  Future<void> _initialize() async {
    try {
      final items = await _storageRepository.getItems();
      emit(StorageLoaded(items: items));
    } catch (e) {
      log(e.toString());
      _emit(StorageError(e.toString()));
    }
  }

  Future<void> createItem(String name) async {
    try {
      emit(StorageCreate());
      final items = await _storageRepository.createItem(name);
      emit(StorageLoaded(items: items));
    } catch (e) {
      log(e.toString());
      _emit(StorageError(e.toString()));
    }
  }

  Future<void> removeItem(Item item) async {
    try {
      emit(StorageDelete());
      final items = await _storageRepository.removeItem(item);
      emit(StorageLoaded(items: items));
    } catch (e) {
      log(e.toString());
      _emit(StorageError(e.toString()));
    }
  }
}

import 'dart:async';
import 'dart:developer';

import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/data/cart_repository.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_app_first/my/models/item_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit({
    required this._storageRepository,
    required this._cartRepository,
  }) : super(const CartInitial());

  final StorageRepository _storageRepository;
  final CartRepository _cartRepository;
  StreamSubscription<Item>? _deletedItemsSubscription;

  @override
  Future<void> close() {
    _deletedItemsSubscription?.cancel();
    return super.close();
  }

  void _subscribe() {
    _deletedItemsSubscription = _storageRepository.deletedItems.listen((item) {
      unawaited(removeItemId(item.id));
    });
  }

  Future<void> initialize() async {
    if (state is! CartInitial) {
      return;
    }

    _subscribe();

    try {
      emit(const CartLoading());
      final itemIds = await _cartRepository.getItems();
      emit(CartLoaded(itemIds: itemIds));
    } catch (e) {
      log(e.toString());
      emit(CartError(e.toString()));
    }
  }

  bool isInCart(String id) {
    final state = this.state;
    return state is CartLoaded && state.itemIds.contains(id);
  }

  Future<void> addItemId(String id) async {
    try {
      emit(const CartLoading());
      final itemIds = await _cartRepository.addItem(id);
      emit(CartLoaded(itemIds: itemIds));
    } catch (e) {
      log(e.toString());
      emit(CartError(e.toString()));
    }
  }

  Future<void> removeItemId(String id) async {
    try {
      emit(const CartLoading());
      final itemIds = await _cartRepository.removeItem(id);
      emit(CartLoaded(itemIds: itemIds));
    } catch (e) {
      log(e.toString());
      emit(CartError(e.toString()));
    }
  }

  Future<void> updateItems() async {
    print('updateItems');
    final state = this.state;
    if (state is! CartLoaded ||
        state.itemIds.isEmpty ||
        state.items.isNotEmpty) {
      return;
    }

    try {
      emit(const CartLoading());
      final items = await _storageRepository.getItems(itemIds: state.itemIds);
      emit(state.copyWith(items: items));
    } catch (e) {
      log(e.toString());
      emit(CartError(e.toString()));
    }
  }
}

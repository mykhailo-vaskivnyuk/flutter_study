import 'package:equatable/equatable.dart';
import 'package:flutter_app_first/my/models/item_model.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartError extends CartState {
  const CartError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CartLoaded extends CartState {
  const CartLoaded({
    required this.itemIds,
    this.items = const [],
  });

  final List<String> itemIds;
  final List<Item> items;

  CartLoaded copyWith({
    List<String>? itemIds,
    List<Item>? items,
  }) {
    return CartLoaded(
      itemIds: List.from(itemIds ?? this.itemIds),
      items: List.from(items ?? this.items),
    );
  }

  @override
  List<Object?> get props => [itemIds, items];
}

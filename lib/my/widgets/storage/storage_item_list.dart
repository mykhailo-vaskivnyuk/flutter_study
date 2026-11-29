import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/cubits/storage_cubit.dart';
import 'package:flutter_app_first/my/cubits/storage_state.dart';
import 'package:flutter_app_first/my/widgets/storage/storage_item_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StorageItemList extends StatelessWidget {
  const StorageItemList({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.read<StorageCubit>().state;
    final cart = context.read<CartCubit>().state;

    switch (storage) {
      case StorageInitial():
      case StorageLoading():
        return const Center();
      case StorageError():
        return Center(child: Text(storage.message));
      case StorageLoaded():
    }

    switch (cart) {
      case CartError():
        return Center(child: Text(cart.message));
      default:
    }

    final items = storage.items;

    if (items.isEmpty) {
      return const Center(child: Text('Storage is empty'));
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return StorageItemTile(
          item: item,
          inCart: context.read<CartCubit>().isInCart(item.id),
          onAddToCart: () => context.read<CartCubit>().addItemId(item.id),
          onDelete: () => context.read<StorageCubit>().removeItem(item),
        );
      },
    );
  }
}

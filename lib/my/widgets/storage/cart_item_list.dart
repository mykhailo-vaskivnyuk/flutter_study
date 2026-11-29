import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/widgets/storage/cart_item_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartItemList extends StatelessWidget {
  const CartItemList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) => current is! CartLoading,
      builder: (context, state) {
        switch (state) {
          case CartInitial():
          case CartLoading():
            return const Center();
          case CartError():
            return Center(child: Text(state.message));
          case CartLoaded():
        }

        final items = state.items;
        if (items.isEmpty) {
          return const Center(child: Text('Cart is empty'));
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return CartItemTile(
              item: item,
              onDelete: () => context.read<CartCubit>().removeItemId(item.id),
            );
          },
        );
      },
    );
  }
}

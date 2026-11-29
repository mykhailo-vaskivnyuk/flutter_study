import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/widgets/storage/cart_item_list.dart';
import 'package:flutter_app_first/my/widgets/storage/content_with_loader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Cart'),
      ),
      body: BlocListener<CartCubit, CartState>(
        listenWhen: (previous, current) => current is CartLoaded,
        listener: (context, state) {
          context.read<CartCubit>().updateItems();
        },
        child: ContentWithLoader<CartState, CartCubit, CartLoading>(
          child: const CartItemList(),
        ),
      ),
    );
  }
}

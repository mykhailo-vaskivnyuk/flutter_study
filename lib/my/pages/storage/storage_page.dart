import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/cart_state.dart';
import 'package:flutter_app_first/my/cubits/storage_cubit.dart';
import 'package:flutter_app_first/my/cubits/storage_state.dart';
import 'package:flutter_app_first/my/widgets/storage/cart_button.dart';
import 'package:flutter_app_first/my/widgets/storage/content_with_loader.dart';
import 'package:flutter_app_first/my/widgets/storage/create_item_button.dart';
import 'package:flutter_app_first/my/widgets/storage/snack_bar.dart';
import 'package:flutter_app_first/my/widgets/storage/storage_badge.dart';
import 'package:flutter_app_first/my/widgets/storage/storage_item_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StoragePage extends StatelessWidget {
  const StoragePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Storage Page'),
        actions: [
          const StorageBadge(),
          const SizedBox(width: 24),
          const CartButton(),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<StorageCubit, StorageState>(
            listenWhen: (previous, current) =>
                previous is StorageCreate && current is StorageLoaded,
            listener: (context, state) =>
                showSnackBar(context, 'item added to storage'),
          ),
          BlocListener<StorageCubit, StorageState>(
            listenWhen: (previous, current) =>
                previous is StorageDelete && current is StorageLoaded,
            listener: (context, state) =>
                showSnackBar(context, 'item removed from storage'),
          ),
        ],
        child: ContentWithLoader<StorageState, StorageCubit, StorageLoading>(
          otherLoader:
              const ContentWithLoader<CartState, CartCubit, CartLoading>(),
          child: _buildContent(context),
        ),
      ),
      floatingActionButton: const CreateItemButton(),
    );
  }

  Widget _buildContent(BuildContext context) {
    context.read<StorageCubit>().initialize();
    context.read<CartCubit>().initialize();

    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) => current is! CartLoading,
      builder: (context, state) {
        return BlocBuilder<StorageCubit, StorageState>(
          buildWhen: (previous, current) => current is! StorageLoading,
          builder: (context, state) {
            return StorageItemList();
          },
        );
      },
    );
  }
}

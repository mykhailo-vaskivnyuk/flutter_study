import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/cubits/storage_cubit.dart';
import 'package:flutter_app_first/my/cubits/storage_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StorageBadge extends StatelessWidget {
  const StorageBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StorageCubit, StorageState>(
      buildWhen: (previous, current) => current is StorageLoaded,
      builder: (context, state) {
        final count = state is StorageLoaded ? state.items.length : 0;

        return Badge.count(
          count: count,
          isLabelVisible: count > 0,
          child: const Icon(Icons.inventory_2_outlined),
        );
      },
    );
  }
}

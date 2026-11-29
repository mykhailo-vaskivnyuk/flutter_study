import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/cubits/storage_cubit.dart';
import 'package:flutter_app_first/my/cubits/storage_state.dart';
import 'package:flutter_app_first/my/widgets/storage/content_with_loader.dart';
import 'package:flutter_app_first/my/widgets/storage/create_item_form.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CreateItemPage extends StatefulWidget {
  const CreateItemPage({super.key});

  @override
  State<CreateItemPage> createState() => _CreateItemPageState();
}

class _CreateItemPageState extends State<CreateItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Create Item'),
      ),
      body: BlocListener<StorageCubit, StorageState>(
        listenWhen: (previous, current) => current is StorageLoaded,
        listener: (context, state) {
          context.pop();
        },
        child: ContentWithLoader<StorageState, StorageCubit, StorageCreate>(
          child: _content(),
        ),
      ),
    );
  }

  Widget _content() {
    return BlocBuilder<StorageCubit, StorageState>(
      buildWhen: (previous, current) => current is! StorageLoading,
      builder: (context, state) {
        switch (state) {
          case StorageError():
            return Center(child: Text(state.message));
          case StorageLoaded():
            return Padding(
              padding: const EdgeInsets.all(16),
              child: CreateItemForm(
                formKey: _formKey,
                nameController: _nameController,
                onSave: _save,
              ),
            );
          default:
            return const Center();
        }
      },
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final cubit = context.read<StorageCubit>();
      final name = _nameController.text.trim();

      cubit.createItem(name);
    }
  }
}

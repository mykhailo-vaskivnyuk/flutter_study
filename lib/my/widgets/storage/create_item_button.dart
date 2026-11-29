import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CreateItemButton extends StatelessWidget {
  const CreateItemButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      tooltip: 'Add item',
      onPressed: () => context.push('storage/create-item'),
      child: const Icon(Icons.add),
    );
  }
}

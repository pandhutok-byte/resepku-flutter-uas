import 'package:flutter/material.dart';

import '../model/recipe_lists.dart';
import '../viewmodel/recipe_lists_store.dart';

class LocalListBody extends StatelessWidget {
  const LocalListBody({super.key, required this.store, required this.builder});

  final RecipeListsStore store;
  final Widget Function(RecipeLists lists) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, child) {
      if (store.loadFailed) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Data tersimpan gagal dibuka.'),
              TextButton(onPressed: store.load, child: const Text('Coba Lagi')),
            ],
          ),
        );
      }
      final lists = store.lists;
      if (lists == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return builder(lists);
    },
  );
}

Future<void> saveListChange(
  BuildContext context,
  RecipeListsStore store,
  RecipeLists Function(RecipeLists) change, {
  String? successMessage,
}) async {
  try {
    await store.update(change);
  } on Exception {
    if (context.mounted) {
      _showMessage(context, 'Perubahan gagal disimpan. Coba lagi.');
    }
    return;
  }
  if (context.mounted && successMessage != null) {
    _showMessage(context, successMessage);
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

import 'package:flutter/material.dart';

import '../model/recipe_lists.dart';
import '../viewmodel/recipe_lists_store.dart';
import 'local_list_body.dart';

class ShoppingPage extends StatelessWidget {
  const ShoppingPage({super.key, required this.store});

  final RecipeListsStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar Belanja')),
    body: LocalListBody(
      store: store,
      builder: (lists) {
        if (lists.shopping.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Daftar belanja masih kosong. Tambahkan bahan dari detail resep.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final groups = <String, List<ShoppingItem>>{};
        for (final item in lists.shopping) {
          groups.putIfAbsent(item.mealId, () => []).add(item);
        }
        final checked = lists.shopping.where((item) => item.checked).length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '$checked dari ${lists.shopping.length} bahan sudah dibeli',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final group in groups.values)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Text(
                        group.first.recipe,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    for (final item in group)
                      Row(
                        key: ValueKey(item.key),
                        children: [
                          Expanded(
                            child: CheckboxListTile(
                              controlAffinity: ListTileControlAffinity.leading,
                              value: item.checked,
                              title: Text(
                                item.name,
                                style: item.checked
                                    ? const TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                      )
                                    : null,
                              ),
                              subtitle: Text(
                                item.measure.isEmpty
                                    ? 'Takaran tidak tersedia'
                                    : item.measure,
                              ),
                              onChanged: store.saving
                                  ? null
                                  : (value) => saveListChange(
                                      context,
                                      store,
                                      (lists) => lists.checkItem(item, value!),
                                    ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus ${item.name} dari daftar belanja',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: store.saving
                                ? null
                                : () => saveListChange(
                                    context,
                                    store,
                                    (lists) => lists.removeItem(item),
                                  ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

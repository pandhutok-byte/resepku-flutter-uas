import 'package:flutter/material.dart';

import '../viewmodel/recipe_lists_store.dart';
import 'detail.dart';
import 'local_list_body.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.store});

  final RecipeListsStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Favorit')),
    body: LocalListBody(
      store: store,
      builder: (lists) {
        if (lists.favorites.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada resep favorit. Simpan resep dari halaman detail.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: lists.favorites.length,
          itemBuilder: (context, index) {
            final meal = lists.favorites[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.restaurant_menu),
                title: Text(meal.name),
                subtitle: meal.category == '-' ? null : Text(meal.category),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MealDetailPage(
                      mealId: meal.id,
                      savedMeal: meal,
                      store: store,
                    ),
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'Hapus ${meal.name} dari favorit',
                  icon: const Icon(Icons.favorite),
                  onPressed: store.saving
                      ? null
                      : () => saveListChange(
                          context,
                          store,
                          (lists) => lists.toggleFavorite(meal),
                        ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

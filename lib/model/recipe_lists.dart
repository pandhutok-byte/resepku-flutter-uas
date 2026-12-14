import 'dart:convert';

import 'meal.dart';

class ShoppingItem {
  const ShoppingItem({
    required this.mealId,
    required this.recipe,
    required this.index,
    required this.name,
    required this.measure,
    this.checked = false,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    mealId: json['mealId'] as String,
    recipe: json['recipe'] as String,
    index: json['index'] as int,
    name: json['name'] as String,
    measure: json['measure'] as String,
    checked: json['checked'] as bool,
  );

  final String mealId;
  final String recipe;
  final int index;
  final String name;
  final String measure;
  final bool checked;

  (String, int) get key => (mealId, index);

  ShoppingItem withChecked(bool value) => ShoppingItem(
    mealId: mealId,
    recipe: recipe,
    index: index,
    name: name,
    measure: measure,
    checked: value,
  );

  Map<String, dynamic> toJson() => {
    'mealId': mealId,
    'recipe': recipe,
    'index': index,
    'name': name,
    'measure': measure,
    'checked': checked,
  };
}

class RecipeLists {
  RecipeLists({
    Iterable<Meal> favorites = const [],
    Iterable<ShoppingItem> shopping = const [],
  }) : favorites = List.unmodifiable(favorites),
       shopping = List.unmodifiable(shopping);

  factory RecipeLists.decode(String? raw) {
    if (raw == null) return RecipeLists();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return RecipeLists(
      favorites: (json['favorites'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(Meal.fromJson),
      shopping: (json['shopping'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(ShoppingItem.fromJson),
    );
  }

  final List<Meal> favorites;
  final List<ShoppingItem> shopping;

  bool isFavorite(String id) => favorites.any((meal) => meal.id == id);

  RecipeLists toggleFavorite(Meal meal) => RecipeLists(
    favorites: isFavorite(meal.id)
        ? favorites.where((favorite) => favorite.id != meal.id)
        : [...favorites, meal],
    shopping: shopping,
  );

  RecipeLists addIngredients(Meal meal) {
    final existing = shopping.map((item) => item.key).toSet();
    return RecipeLists(
      favorites: favorites,
      shopping: [
        ...shopping,
        for (final (index, ingredient) in meal.ingredients.indexed)
          if (!existing.contains((meal.id, index)))
            ShoppingItem(
              mealId: meal.id,
              recipe: meal.name,
              index: index,
              name: ingredient.name,
              measure: ingredient.measure,
            ),
      ],
    );
  }

  RecipeLists checkItem(ShoppingItem item, bool checked) => RecipeLists(
    favorites: favorites,
    shopping: shopping.map(
      (entry) => entry.key == item.key ? entry.withChecked(checked) : entry,
    ),
  );

  RecipeLists removeItem(ShoppingItem item) => RecipeLists(
    favorites: favorites,
    shopping: shopping.where((entry) => entry.key != item.key),
  );

  String encode() => jsonEncode({
    'favorites': favorites.map((meal) => meal.toJson()).toList(),
    'shopping': shopping.map((item) => item.toJson()).toList(),
  });
}

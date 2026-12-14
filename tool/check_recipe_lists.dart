import 'dart:io';

import 'package:resepku_uas/model/meal.dart';
import 'package:resepku_uas/model/recipe_lists.dart';

void main() {
  final chicken = Meal.fromJson({
    'idMeal': '10',
    'strMeal': 'Ayam Bawang',
    'strIngredient1': 'Bawang putih',
    'strMeasure1': '2 siung',
    'strIngredient2': 'Ayam',
    'strMeasure2': '250 g',
    'strInstructions': 'Masak ayam bersama bawang.',
  });
  final soup = Meal.fromJson({
    'idMeal': '11',
    'strMeal': 'Sup Sayur',
    'strIngredient1': 'Bawang putih',
    'strMeasure1': '1 sdt',
  });
  final empty = RecipeLists.decode(null);
  check(
    empty.favorites.isEmpty && empty.shopping.isEmpty,
    'Daftar awal kosong',
  );

  final withFavorite = empty.toggleFavorite(chicken);
  check(withFavorite.isFavorite(chicken.id), 'Simpan resep favorit');
  final withShopping = withFavorite
      .addIngredients(chicken)
      .addIngredients(chicken)
      .addIngredients(soup);
  check(withShopping.shopping.length == 3, 'Bahan resep yang sama tidak ganda');
  check(
    withShopping.shopping.first.measure == '2 siung' &&
        withShopping.shopping.last.measure == '1 sdt',
    'Bahan dari resep berbeda menyimpan takaran masing-masing',
  );

  final withCheck = withShopping.checkItem(withShopping.shopping.first, true);
  final restored = RecipeLists.decode(withCheck.encode());
  check(
    restored.favorites.single.instructions == chicken.instructions &&
        restored.favorites.single.ingredients.length == 2 &&
        restored.shopping.first.checked,
    'Favorit, bahan, dan status centang bertahan setelah baca ulang JSON',
  );
  final removed = restored.removeItem(restored.shopping.first);
  check(removed.shopping.length == 2, 'Hapus satu bahan');
  final readded = removed.addIngredients(chicken);
  check(readded.shopping.length == 3, 'Tambahkan kembali bahan yang dihapus');
  check(
    readded.toggleFavorite(chicken).favorites.isEmpty &&
        readded.favorites.length == 1,
    'Hapus favorit dan pertahankan snapshot sebelumnya',
  );
}

void check(bool passed, String scenario) {
  if (!passed) throw StateError(scenario);
  stdout.writeln('LULUS - $scenario');
}

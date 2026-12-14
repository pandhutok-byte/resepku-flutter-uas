import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resepku_uas/main.dart';
import 'package:resepku_uas/model/meal.dart';
import 'package:resepku_uas/viewmodel/fetchmeal.dart';
import 'package:resepku_uas/viewmodel/recipe_lists_store.dart';

final recipe = Meal.fromJson({
  'idMeal': '1',
  'strMeal': 'Ayam Bawang',
  'strCategory': 'Chicken',
  'strArea': 'Indonesian',
  'strIngredient1': 'Bawang putih',
  'strMeasure1': '2 siung',
  'strIngredient2': 'Ayam',
  'strMeasure2': '250 g',
  'strInstructions': 'Masak ayam bersama bawang.',
});

class TestMeals extends FetchMeal {
  bool failSearch = false;
  String? selectedCategory;
  int detailRequests = 0;
  int randomRequests = 0;

  @override
  Future<List<String>> getCategories() async => ['Chicken', 'Seafood'];

  @override
  Future<List<Meal>> searchMeals(String query) async {
    if (failSearch) throw StateError('Koneksi terputus');
    return query == 'tanpa hasil' ? [] : [recipe];
  }

  @override
  Future<List<Meal>> getMealsByCategory(String category) async {
    selectedCategory = category;
    return [recipe];
  }

  @override
  Future<Meal> getRandomMeal() async {
    randomRequests++;
    return recipe;
  }

  @override
  Future<Meal> getMealDetail(String id) async {
    detailRequests++;
    return recipe;
  }
}

void main() {
  testWidgets('Pencarian, kategori, resep acak, dan pemulihan error', (
    tester,
  ) async {
    final api = TestMeals();
    final store = RecipeListsStore.withStorage(() async => null, (_) async {});
    await tester.pumpWidget(ResepKuApp(fetchMeal: api, store: store));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'tanpa hasil');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining('Resep tidak ditemukan'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Chicken'));
    await tester.pumpAndSettle();
    expect(api.selectedCategory, 'Chicken');
    expect(find.text('Ayam Bawang'), findsOneWidget);

    await tester.tap(find.byTooltip('Resep acak'));
    await tester.pumpAndSettle();
    expect(api.randomRequests, 1);
    expect(find.text('Detail Resep'), findsOneWidget);
    expect(find.text('Bawang putih'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    api.failSearch = true;
    await tester.tap(find.text('Rekomendasi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Resep gagal dimuat'), findsOneWidget);
    api.failSearch = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Ayam Bawang'), findsOneWidget);
  });

  testWidgets(
    'Favorit dan bahan tetap tersedia setelah aplikasi dibuka ulang',
    (tester) async {
      String? stored;
      RecipeListsStore makeStore() =>
          RecipeListsStore.withStorage(() async => stored, (value) async {
            stored = value;
          });

      final api = TestMeals();
      await tester.pumpWidget(ResepKuApp(fetchMeal: api, store: makeStore()));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Favorit'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Belum ada resep favorit'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ayam Bawang'));
      await tester.pumpAndSettle();
      final favoriteButton = find.text('Simpan favorit');
      await tester.ensureVisible(favoriteButton);
      await tester.tap(favoriteButton);
      await tester.pumpAndSettle();
      expect(find.text('Hapus favorit'), findsOneWidget);
      final shoppingButton = find.text('Tambah bahan');
      await tester.ensureVisible(shoppingButton);
      await tester.tap(shoppingButton);
      await tester.pumpAndSettle();
      expect(find.text('Bahan sudah ditambahkan'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(ResepKuApp(fetchMeal: api, store: makeStore()));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Favorit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayam Bawang'));
      await tester.pumpAndSettle();
      expect(api.detailRequests, 1);
      expect(find.text('Hapus favorit'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus Ayam Bawang dari favorit'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Belum ada resep favorit'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Daftar Belanja'));
      await tester.pumpAndSettle();
      expect(find.text('2 siung'), findsOneWidget);
      await tester.tap(find.text('Bawang putih'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 2 bahan sudah dibeli'), findsOneWidget);
      await tester.tap(find.byTooltip('Hapus Ayam dari daftar belanja'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 1 bahan sudah dibeli'), findsOneWidget);
      expect(find.text('250 g'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(ResepKuApp(fetchMeal: api, store: makeStore()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Daftar Belanja'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 1 bahan sudah dibeli'), findsOneWidget);
    },
  );

  testWidgets('Gagal menulis tidak mengubah favorit yang ditampilkan', (
    tester,
  ) async {
    final store = RecipeListsStore.withStorage(
      () async => null,
      (_) async => throw Exception('Penyimpanan tidak tersedia'),
    );
    await tester.pumpWidget(ResepKuApp(fetchMeal: TestMeals(), store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayam Bawang'));
    await tester.pumpAndSettle();
    final button = find.text('Simpan favorit');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Perubahan gagal disimpan. Coba lagi.'), findsOneWidget);
    expect(button, findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';

import 'view/home.dart';
import 'viewmodel/fetchmeal.dart';
import 'viewmodel/recipe_lists_store.dart';

void main() {
  runApp(const ResepKuApp());
}

class ResepKuApp extends StatefulWidget {
  const ResepKuApp({super.key, this.fetchMeal, this.store});

  final FetchMeal? fetchMeal;
  final RecipeListsStore? store;

  @override
  State<ResepKuApp> createState() => _ResepKuAppState();
}

class _ResepKuAppState extends State<ResepKuApp> {
  late final RecipeListsStore store;

  @override
  void initState() {
    super.initState();
    store = widget.store ?? RecipeListsStore();
    unawaited(store.load());
  }

  @override
  void dispose() {
    if (widget.store == null) store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2E7D32);

    return MaterialApp(
      title: 'ResepKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      home: Home(store: store, fetchMeal: widget.fetchMeal),
    );
  }
}

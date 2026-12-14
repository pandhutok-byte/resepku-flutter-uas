import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/recipe_lists.dart';

class RecipeListsStore extends ChangeNotifier {
  factory RecipeListsStore() {
    final preferences = SharedPreferencesAsync();
    return RecipeListsStore.withStorage(
      () => preferences.getString(storageKey),
      (value) => preferences.setString(storageKey, value),
    );
  }

  RecipeListsStore.withStorage(this._read, this._write);

  static const storageKey = 'resepku.lists.v1';

  final Future<String?> Function() _read;
  final Future<void> Function(String) _write;
  RecipeLists? lists;
  bool loadFailed = false;
  bool saving = false;
  bool _disposed = false;

  Future<void> load() async {
    loadFailed = false;
    _notify();
    try {
      lists = RecipeLists.decode(await _read());
    } on Exception {
      loadFailed = true;
    } on TypeError {
      loadFailed = true;
    }
    _notify();
  }

  Future<void> update(RecipeLists Function(RecipeLists) change) async {
    final current = lists;
    if (current == null || saving) return;

    saving = true;
    _notify();
    try {
      final updated = change(current);
      await _write(updated.encode());
      lists = updated;
    } finally {
      saving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/recipe.dart';
import 'auth_provider.dart';

/// The favorites list. Each recipe is stored as a JSON string in
/// shared_preferences, so it is still there after restarting the app.
class FavoritesNotifier extends StateNotifier<List<Recipe>> {
  FavoritesNotifier(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static List<Recipe> _read(SharedPreferences prefs) {
    final List<String> raw =
        prefs.getStringList(PrefKeys.favorites) ?? <String>[];
    final List<Recipe> recipes = <Recipe>[];
    for (final String item in raw) {
      try {
        final dynamic decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          recipes.add(Recipe.fromJson(decoded));
        }
      } on FormatException {
        // Ignore a broken entry instead of crashing the whole list.
      }
    }
    return recipes;
  }

  bool isFavorite(int id) => state.any((Recipe recipe) => recipe.id == id);

  /// Adds the recipe if it is not there, removes it if it is.
  Future<void> toggle(Recipe recipe) async {
    if (isFavorite(recipe.id)) {
      state = state.where((Recipe item) => item.id != recipe.id).toList();
    } else {
      state = <Recipe>[recipe, ...state];
    }
    await _save();
  }

  Future<void> remove(int id) async {
    state = state.where((Recipe recipe) => recipe.id != id).toList();
    await _save();
  }

  Future<void> _save() async {
    final List<String> encoded = state
        .map((Recipe recipe) => jsonEncode(recipe.toJson()))
        .toList();
    await _prefs.setStringList(PrefKeys.favorites, encoded);
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<Recipe>>((ref) {
  return FavoritesNotifier(ref.watch(sharedPreferencesProvider));
});

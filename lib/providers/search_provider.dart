import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipe.dart';
import '../models/recipe_page.dart';
import '../services/recipe_service.dart';
import 'recipes_provider.dart';

/// State of the search screen.
class SearchState {
  const SearchState({
    this.query = '',
    this.results = const <Recipe>[],
    this.isLoading = false,
    this.hasSearched = false,
    this.error,
  });

  final String query;
  final List<Recipe> results;
  final bool isLoading;

  /// true once we have asked the server at least once, so the screen can show
  /// "no results" instead of the empty starting hint.
  final bool hasSearched;
  final String? error;
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this._service) : super(const SearchState());

  final RecipeService _service;

  /// The pending debounce timer (see [onQueryChanged]).
  Timer? _debounce;

  /// Counts requests, so a slow old answer can never overwrite a newer one.
  int _requestId = 0;

  /// DEBOUNCE: called on every keystroke, but it waits 400ms of silence before
  /// sending anything. Typing "pizza" then makes ONE request, not five.
  void onQueryChanged(String value) {
    _debounce?.cancel();
    final String clean = value.trim();
    if (clean.length < 2) {
      // Too short to search: reset the screen, but keep what was typed.
      _requestId++;
      state = SearchState(query: clean);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => search(clean));
  }

  Future<void> search(String query) async {
    _debounce?.cancel();
    final String clean = query.trim();
    if (clean.length < 2) {
      return;
    }
    final int requestId = ++_requestId;
    state = SearchState(query: clean, isLoading: true, hasSearched: true);
    try {
      final RecipePage page = await _service.searchRecipes(clean, limit: 20);
      if (requestId != _requestId) {
        return; // a newer search already started: drop this old answer
      }
      state = SearchState(
        query: clean,
        results: page.recipes,
        hasSearched: true,
      );
    } catch (error) {
      if (requestId != _requestId) {
        return;
      }
      state = SearchState(
        query: clean,
        hasSearched: true,
        error: error.toString(),
      );
    }
  }

  void clear() => state = const SearchState();

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref.watch(recipeServiceProvider));
});

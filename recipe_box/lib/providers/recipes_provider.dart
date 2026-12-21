import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../models/recipe.dart';
import '../models/recipe_page.dart';
import '../services/recipe_service.dart';

/// One shared RecipeService instance for the whole app.
final recipeServiceProvider = Provider<RecipeService>((ref) => RecipeService());

/// State of the home list: the recipes, the tag chips and the paging flags.
class RecipesState {
  const RecipesState({
    this.recipes = const <Recipe>[],
    this.tags = const <String>[],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.total = 0,
    this.selectedTag,
    this.error,
  });

  final List<Recipe> recipes;

  /// The tags that come from GET /recipes/tags (used by the filter chips).
  final List<String> tags;

  final bool isLoading; // the first page is loading
  final bool isLoadingMore; // an extra page is loading
  final bool hasMore; // false when we reached the last page
  final int total; // how many recipes the server says there are
  final String? selectedTag; // null = no filter ("All")
  final String? error;

  RecipesState copyWith({
    List<Recipe>? recipes,
    List<String>? tags,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? total,
    String? selectedTag,
    bool clearSelectedTag = false,
    String? error,
    bool clearError = false,
  }) {
    return RecipesState(
      recipes: recipes ?? this.recipes,
      tags: tags ?? this.tags,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      total: total ?? this.total,
      selectedTag: clearSelectedTag ? null : (selectedTag ?? this.selectedTag),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Loads the recipes and appends the next page when the user scrolls.
///
/// PAGINATION with skip/limit: we ask for `limit` recipes starting at `skip`,
/// where `skip` is how many we already have. We stop when the number of loaded
/// recipes reaches `total`.
class RecipesNotifier extends StateNotifier<RecipesState> {
  RecipesNotifier(this._service) : super(const RecipesState(isLoading: true)) {
    // Start the first request in a microtask: that runs after the current
    // build finishes, so we never change state while the tree is building.
    Future<void>.microtask(loadFirstPage);
  }

  final RecipeService _service;

  Future<void> loadFirstPage() async {
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: true,
      clearError: true,
    );
    await _loadTagsOnce();
    await _fetch(skip: 0, replace: true);
  }

  /// Called by the tag chips. null means "All".
  Future<void> selectTag(String? tag) async {
    state = state.copyWith(
      selectedTag: tag,
      clearSelectedTag: tag == null,
      recipes: const <Recipe>[],
      total: 0,
      isLoading: true,
      isLoadingMore: false,
      hasMore: true,
      clearError: true,
    );
    await _fetch(skip: 0, replace: true);
  }

  /// Called by the Home screen when the scroll reaches the end.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _fetch(skip: state.recipes.length, replace: false);
  }

  /// The footer button after a failed "load more". It re-opens the door and
  /// tries again (a plain loadMore() would return early, because hasMore is
  /// false after a failure).
  Future<void> retryLoadMore() async {
    state = state.copyWith(hasMore: true, clearError: true);
    await loadMore();
  }

  Future<void> _fetch({required int skip, required bool replace}) async {
    try {
      final String? tag = state.selectedTag;
      final RecipePage page = tag == null
          ? await _service.fetchRecipes(limit: ApiConstants.pageSize, skip: skip)
          : await _service.fetchRecipesByTag(
              tag,
              limit: ApiConstants.pageSize,
              skip: skip,
            );
      final List<Recipe> merged = replace
          ? page.recipes
          : <Recipe>[...state.recipes, ...page.recipes];

      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        recipes: merged,
        total: page.total,
        hasMore: merged.length < page.total,
        clearError: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: error.toString(),
        // Stop the scroll listener from retrying in a loop while offline; the
        // footer button (retryLoadMore) is what the user presses instead.
        hasMore: false,
      );
    }
  }

  /// The tag chips are a nice extra: if they fail, the list still works.
  Future<void> _loadTagsOnce() async {
    if (state.tags.isNotEmpty) {
      return;
    }
    try {
      final List<String> tags = await _service.fetchTags();
      state = state.copyWith(tags: tags);
    } catch (_) {
      return;
    }
  }
}

final recipesProvider =
    StateNotifierProvider<RecipesNotifier, RecipesState>((ref) {
  return RecipesNotifier(ref.watch(recipeServiceProvider));
});

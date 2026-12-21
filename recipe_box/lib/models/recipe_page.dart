import 'recipe.dart';

/// One page of recipes.
///
/// /recipes, /recipes/search and /recipes/tag/{tag} all answer with the same
/// shape: `{ recipes: [...], total: 50, skip: 0, limit: 10 }`.
/// `total` is the important number: it tells us whether another page exists.
class RecipePage {
  const RecipePage({
    required this.recipes,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Recipe> recipes;
  final int total;
  final int skip;
  final int limit;

  factory RecipePage.fromJson(Map<String, dynamic> json) {
    final Object? rawList = json['recipes'];
    final List<Recipe> items = rawList is List
        ? rawList.whereType<Map<String, dynamic>>().map(Recipe.fromJson).toList()
        : <Recipe>[];

    return RecipePage(
      recipes: items,
      total: (json['total'] as num?)?.toInt() ?? items.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? items.length,
    );
  }
}

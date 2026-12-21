import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants.dart';
import '../models/recipe.dart';
import '../providers/favorites_provider.dart';
import 'recipe_image.dart';

/// One row of the list: image + name + cuisine + rating + time, and a favorite
/// button on the right. The same widget is used on Home, Search and Favorites.
class RecipeCard extends ConsumerWidget {
  const RecipeCard({super.key, required this.recipe, this.onRemove});

  final Recipe recipe;

  /// When given, a delete button is shown instead of the favorite heart
  /// (that is how the favorites screen removes a recipe).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    // `select` rebuilds this card only when THIS recipe's favorite state changes.
    final bool isFavorite = ref.watch(
      favoritesProvider.select(
        (List<Recipe> list) => list.any((Recipe item) => item.id == recipe.id),
      ),
    );

    final String tagsText = recipe.tags.take(2).join(' • ');

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.recipeDetailsPath(recipe.id),
          extra: recipe,
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              RecipeImage(recipe: recipe, width: 92, height: 92),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Icon(Icons.star_rounded, size: 14, color: scheme.tertiary),
                        const SizedBox(width: 2),
                        Text(recipe.ratingText, style: theme.textTheme.bodySmall),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            recipe.cuisine.isEmpty ? 'Recipe' : recipe.cuisine,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule,
                          size: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${recipe.totalTimeMinutes} min',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.people_outline,
                          size: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${recipe.servings}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (tagsText.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        tagsText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: 'Remove from favorites',
                  onPressed: onRemove,
                  icon: Icon(Icons.delete_outline, color: scheme.error),
                )
              else
                IconButton(
                  tooltip: isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  onPressed: () =>
                      ref.read(favoritesProvider.notifier).toggle(recipe),
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

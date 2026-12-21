import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipe.dart';
import '../providers/favorites_provider.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';

/// Shows the saved recipes. The list comes from shared_preferences, so it is
/// still here after the app restarts.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final List<Recipe> favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.isEmpty
          ? const EmptyView(
              message: 'No favorites yet.\nTap the heart on a recipe to save it.',
              icon: Icons.favorite_border,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    '${favorites.length} saved',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: favorites.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final Recipe recipe = favorites[index];
                      return RecipeCard(
                        key: ValueKey<int>(recipe.id),
                        recipe: recipe,
                        onRemove: () => ref
                            .read(favoritesProvider.notifier)
                            .remove(recipe.id),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

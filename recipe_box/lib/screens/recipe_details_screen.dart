import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipe.dart';
import '../providers/favorites_provider.dart';
import '../providers/recipes_provider.dart';
import '../services/recipe_service.dart';
import '../widgets/recipe_image.dart';
import '../widgets/state_views.dart';

/// Details screen. It normally receives the whole Recipe through go_router's
/// `extra`. If it was opened with only the id (a deep link), it loads the
/// recipe itself from GET /recipes/{id}.
class RecipeDetailsScreen extends ConsumerStatefulWidget {
  const RecipeDetailsScreen({
    super.key,
    required this.recipeId,
    this.initialRecipe,
  });

  final int recipeId;
  final Recipe? initialRecipe;

  @override
  ConsumerState<RecipeDetailsScreen> createState() =>
      _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends ConsumerState<RecipeDetailsScreen> {
  Recipe? _recipe;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recipe = widget.initialRecipe;
    if (_recipe == null) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final RecipeService service = ref.read(recipeServiceProvider);
    try {
      final Recipe recipe = await service.fetchRecipeById(widget.recipeId);
      if (!mounted) {
        return;
      }
      setState(() {
        _recipe = recipe;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Recipe? recipe = _recipe;

    return Scaffold(
      appBar: AppBar(title: Text(recipe?.name ?? 'Recipe details')),
      body: _buildBody(recipe),
    );
  }

  Widget _buildBody(Recipe? recipe) {
    if (_isLoading && recipe == null) {
      return const LoadingView(message: 'Loading details...');
    }
    if (_error != null && recipe == null) {
      return ErrorView(message: _error!, onRetry: _load);
    }
    if (recipe == null) {
      return const EmptyView(message: 'This recipe could not be found.');
    }
    return _buildContent(recipe);
  }

  Widget _buildContent(Recipe recipe) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final bool isFavorite = ref.watch(
      favoritesProvider.select(
        (List<Recipe> list) => list.any((Recipe item) => item.id == recipe.id),
      ),
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RecipeImage(
            recipe: recipe,
            width: double.infinity,
            height: 230,
            borderRadius: 0,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(recipe.name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Icon(Icons.star_rounded, size: 18, color: scheme.tertiary),
                    const SizedBox(width: 4),
                    Text(recipe.ratingText, style: theme.textTheme.bodyMedium),
                    const SizedBox(width: 4),
                    Text(
                      '(${recipe.reviewCount} reviews)',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 14),
                    Icon(
                      Icons.restaurant_outlined,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        recipe.cuisine.isEmpty ? 'Recipe' : recipe.cuisine,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _MetaChip(
                      icon: Icons.schedule,
                      label: 'Prep ${recipe.prepTimeMinutes} min',
                    ),
                    _MetaChip(
                      icon: Icons.local_fire_department_outlined,
                      label: 'Cook ${recipe.cookTimeMinutes} min',
                    ),
                    _MetaChip(
                      icon: Icons.people_outline,
                      label: '${recipe.servings} servings',
                    ),
                    _MetaChip(
                      icon: Icons.local_dining_outlined,
                      label: '${recipe.caloriesPerServing} kcal',
                    ),
                    _MetaChip(
                      icon: Icons.signal_cellular_alt,
                      label: recipe.difficulty,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () =>
                      ref.read(favoritesProvider.notifier).toggle(recipe),
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    isFavorite ? 'Remove from favorites' : 'Add to favorites',
                  ),
                ),
                if (recipe.tags.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: recipe.tags
                        .map(
                          (String tag) => Chip(
                            label: Text(tag),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 24),
                Text('Ingredients', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (recipe.ingredients.isEmpty)
                  Text(
                    'No ingredients listed.',
                    style: theme.textTheme.bodySmall,
                  )
                else
                  for (final String ingredient in recipe.ingredients)
                    _BulletRow(text: ingredient),
                const SizedBox(height: 20),
                Text('Instructions', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (recipe.instructions.isEmpty)
                  Text(
                    'No instructions listed.',
                    style: theme.textTheme.bodySmall,
                  )
                else
                  for (int i = 0; i < recipe.instructions.length; i++)
                    _NumberedRow(
                      number: i + 1,
                      text: recipe.instructions[i],
                    ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 8),
                _InfoRow(label: 'Cuisine', value: recipe.cuisine),
                _InfoRow(label: 'Difficulty', value: recipe.difficulty),
                _InfoRow(
                  label: 'Meal type',
                  value: recipe.mealType.isEmpty
                      ? 'N/A'
                      : recipe.mealType.join(', '),
                ),
                _InfoRow(
                  label: 'Total time',
                  value: '${recipe.totalTimeMinutes} minutes',
                ),
                _InfoRow(label: 'Recipe id', value: '${recipe.id}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small rounded label with an icon, used for prep/cook/servings/calories.
class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('•  ', style: theme.textTheme.bodyMedium),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _NumberedRow extends StatelessWidget {
  const _NumberedRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 11,
            backgroundColor: scheme.primaryContainer,
            child: Text(
              '$number',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// A small reusable label/value row.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

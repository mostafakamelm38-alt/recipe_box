import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants.dart';
import '../models/recipe.dart';
import '../providers/auth_provider.dart';
import '../providers/recipes_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';
import '../widgets/tag_filter_bar.dart';

/// Home: a row of tag chips on top of a scrollable list of recipes, with
/// infinite scrolling (pagination) and pull-to-refresh.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// PAGINATION: when we are 300 pixels from the bottom, ask for the next page.
  /// The notifier ignores the call if a page is already loading or we reached
  /// the end, so this can safely fire many times while scrolling.
  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      ref.read(recipesProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final RecipesState state = ref.watch(recipesProvider);
    final AuthState auth = ref.watch(authProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Image.asset('assets/images/logo.png'),
        ),
        title: Text(auth.username.isEmpty ? 'Recipe Box' : 'Hi, ${auth.username}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Favorites',
            onPressed: () => context.push(AppRoutes.favorites),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            tooltip: 'Switch theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addRecipe),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
      body: Column(
        children: <Widget>[
          TagFilterBar(
            tags: state.tags,
            selectedTag: state.selectedTag,
            onSelected: (String? tag) =>
                ref.read(recipesProvider.notifier).selectTag(tag),
          ),
          Expanded(child: _buildBody(state)),
        ],
      ),
    );
  }

  Widget _buildBody(RecipesState state) {
    // 1) Loading the first page.
    if (state.isLoading && state.recipes.isEmpty) {
      return const LoadingView();
    }
    // 2) First page failed: show the message and a retry button.
    if (state.error != null && state.recipes.isEmpty) {
      return ErrorView(
        message: state.error!,
        onRetry: () => ref.read(recipesProvider.notifier).loadFirstPage(),
      );
    }
    // 3) Request worked but there is nothing to show.
    if (state.recipes.isEmpty) {
      return EmptyView(
        message: state.selectedTag == null
            ? 'No recipes to show right now.'
            : 'No recipes with the tag "${state.selectedTag}".',
      );
    }

    // 4) Data.
    return RefreshIndicator(
      onRefresh: () => ref.read(recipesProvider.notifier).loadFirstPage(),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        // +1 for the footer row at the end of the list.
        itemCount: state.recipes.length + 1,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          if (index >= state.recipes.length) {
            return _ListFooter(
              state: state,
              onRetry: () =>
                  ref.read(recipesProvider.notifier).retryLoadMore(),
            );
          }
          final Recipe recipe = state.recipes[index];
          // KEY: one unique key per row, so Flutter keeps the right widget with
          // the right recipe (this is what stops a row from showing another
          // recipe's data after a removal).
          return RecipeCard(
            key: ValueKey<int>(recipe.id),
            recipe: recipe,
          );
        },
      ),
    );
  }
}

/// The last row of the list: spinner, "end of list" text, or a retry button.
class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onRetry});

  final RecipesState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (state.isLoadingMore) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Could not load more.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (!state.hasMore) {
      return Center(
        child: Text(
          'That is all ${state.total} recipes',
          style: theme.textTheme.bodySmall,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipe.dart';
import '../providers/search_provider.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';

/// Search screen: a Form with validation, a debounced text field, and the
/// results list.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  String? _validateQuery(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Type something to search for.';
    }
    if (text.length < 2) {
      return 'Use at least 2 characters.';
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    ref.read(searchProvider.notifier).search(_queryController.text);
  }

  @override
  Widget build(BuildContext context) {
    final SearchState state = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search recipes')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _queryController,
                      textInputAction: TextInputAction.search,
                      validator: _validateQuery,
                      onFieldSubmitted: (_) => _submit(),
                      // DEBOUNCE: the notifier waits 400ms after the last
                      // keystroke, so typing "pasta" sends ONE request.
                      onChanged: (String value) =>
                          ref.read(searchProvider.notifier).onQueryChanged(value),
                      decoration: const InputDecoration(
                        hintText: 'For example: pizza',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Go'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildResults(state)),
        ],
      ),
    );
  }

  Widget _buildResults(SearchState state) {
    if (state.isLoading) {
      return const LoadingView(message: 'Searching...');
    }
    if (state.error != null) {
      return ErrorView(
        message: state.error!,
        onRetry: () => ref.read(searchProvider.notifier).search(state.query),
      );
    }
    if (!state.hasSearched) {
      return const EmptyView(
        message: 'Search for a recipe by name.',
        icon: Icons.search,
      );
    }
    if (state.results.isEmpty) {
      return EmptyView(
        message: 'No recipes found for "${state.query}".',
        icon: Icons.search_off,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: state.results.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        final Recipe recipe = state.results[index];
        return RecipeCard(key: ValueKey<int>(recipe.id), recipe: recipe);
      },
    );
  }
}

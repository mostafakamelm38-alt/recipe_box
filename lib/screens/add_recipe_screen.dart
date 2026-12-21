import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../providers/recipes_provider.dart';
import '../services/recipe_service.dart';

/// The second validated form of the app: it POSTs a new recipe to
/// /recipes/add and shows what the server answered.
class AddRecipeScreen extends ConsumerStatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  ConsumerState<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends ConsumerState<AddRecipeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cuisineController = TextEditingController();
  final TextEditingController _servingsController =
      TextEditingController(text: '2');
  final TextEditingController _prepController = TextEditingController(text: '15');
  final TextEditingController _cookController = TextEditingController(text: '20');
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  String _difficulty = 'Easy';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _cuisineController.dispose();
    _servingsController.dispose();
    _prepController.dispose();
    _cookController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter the recipe name.';
    }
    if (text.length < 3) {
      return 'The name must be at least 3 characters.';
    }
    return null;
  }

  String? _validateCuisine(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter a cuisine, for example Italian.';
    }
    return null;
  }

  String? _validateLongText(String? value, String label) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please add the $label, one per line.';
    }
    return null;
  }

  String? _validateNumber(
    String? value, {
    required String label,
    required int min,
    required int max,
  }) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter $label.';
    }
    final int? parsed = int.tryParse(text);
    if (parsed == null) {
      return 'Numbers only.';
    }
    if (parsed < min || parsed > max) {
      return '$min to $max.';
    }
    return null;
  }

  /// "a\nb\n\nc" -> ["a", "b", "c"]
  List<String> _toLines(String text) {
    return text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
  }

  /// "pizza, italian" -> ["pizza", "italian"]
  List<String> _toTags(String text) {
    return text
        .split(',')
        .map((String tag) => tag.trim())
        .where((String tag) => tag.isNotEmpty)
        .toList();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSubmitting = true);

    final RecipeService service = ref.read(recipeServiceProvider);
    final Map<String, dynamic> body = <String, dynamic>{
      'name': _nameController.text.trim(),
      'cuisine': _cuisineController.text.trim(),
      'difficulty': _difficulty,
      'servings': int.parse(_servingsController.text.trim()),
      'prepTimeMinutes': int.parse(_prepController.text.trim()),
      'cookTimeMinutes': int.parse(_cookController.text.trim()),
      'ingredients': _toLines(_ingredientsController.text),
      'instructions': _toLines(_instructionsController.text),
      'tags': _toTags(_tagsController.text),
      'mealType': <String>[],
      'image': '',
      'rating': 0,
      'reviewCount': 0,
      'caloriesPerServing': 0,
    };

    try {
      final Recipe created = await service.addRecipe(body);
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      await _showResult(created);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _showResult(Recipe created) async {
    final bool? goBack = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Recipe added'),
          content: Text(
            'The server accepted "${created.name}" and gave it the id '
            '${created.id}.\n\n'
            'DummyJSON only simulates POST /recipes/add, so the recipe is not '
            'saved on the server.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Back to home'),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      return;
    }
    if (goBack == true) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add recipe')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'This form sends the recipe to POST /recipes/add.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: _validateName,
                  decoration: const InputDecoration(
                    labelText: 'Recipe name',
                    prefixIcon: Icon(Icons.restaurant_menu),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _cuisineController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: _validateCuisine,
                  decoration: const InputDecoration(
                    labelText: 'Cuisine',
                    hintText: 'Italian, Egyptian, Asian...',
                    prefixIcon: Icon(Icons.public),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Difficulty', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (final String level in <String>[
                      'Easy',
                      'Medium',
                      'Hard',
                    ])
                      ChoiceChip(
                        label: Text(level),
                        selected: _difficulty == level,
                        onSelected: (bool selected) {
                          if (selected) {
                            setState(() => _difficulty = level);
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _servingsController,
                        keyboardType: TextInputType.number,
                        validator: (String? value) => _validateNumber(
                          value,
                          label: 'servings',
                          min: 1,
                          max: 50,
                        ),
                        decoration: const InputDecoration(labelText: 'Servings'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _prepController,
                        keyboardType: TextInputType.number,
                        validator: (String? value) => _validateNumber(
                          value,
                          label: 'prep time',
                          min: 0,
                          max: 600,
                        ),
                        decoration: const InputDecoration(labelText: 'Prep min'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _cookController,
                        keyboardType: TextInputType.number,
                        validator: (String? value) => _validateNumber(
                          value,
                          label: 'cook time',
                          min: 0,
                          max: 600,
                        ),
                        decoration: const InputDecoration(labelText: 'Cook min'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _ingredientsController,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (String? value) =>
                      _validateLongText(value, 'ingredients'),
                  decoration: const InputDecoration(
                    labelText: 'Ingredients',
                    hintText: 'One ingredient per line',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _instructionsController,
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (String? value) =>
                      _validateLongText(value, 'steps'),
                  decoration: const InputDecoration(
                    labelText: 'Instructions',
                    hintText: 'One step per line',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tagsController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Tags (optional)',
                    hintText: 'Dinner, Spicy, Vegetarian',
                    prefixIcon: Icon(Icons.sell_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Send recipe'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

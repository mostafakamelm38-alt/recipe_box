import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_box/models/recipe.dart';

/// A small sample of the real DummyJSON response for /recipes/1.
Map<String, dynamic> sampleJson() {
  return <String, dynamic>{
    'id': 1,
    'name': 'Classic Margherita Pizza',
    'image': 'https://cdn.dummyjson.com/recipe-images/1.webp',
    'cuisine': 'Italian',
    'rating': 4.6,
    'reviewCount': 3,
    'ingredients': <String>['Pizza dough', 'Tomato sauce'],
    'instructions': <String>['Bake it for 15 minutes.'],
    'tags': <String>['Pizza', 'Italian'],
    'prepTimeMinutes': 20,
    'cookTimeMinutes': 15,
    'servings': 4,
    'difficulty': 'Easy',
    'caloriesPerServing': 300,
    'mealType': <String>['Dinner'],
  };
}

void main() {
  test('Recipe.fromJson reads the DummyJSON shape', () {
    final Recipe recipe = Recipe.fromJson(sampleJson());

    expect(recipe.id, 1);
    expect(recipe.name, 'Classic Margherita Pizza');
    expect(recipe.cuisine, 'Italian');
    expect(recipe.rating, 4.6);
    expect(recipe.ratingText, '4.6');
    expect(recipe.ingredients.length, 2);
    expect(recipe.totalTimeMinutes, 35);
  });

  test('toJson then fromJson keeps the data (that is how favorites are saved)',
      () {
    final Recipe original = Recipe.fromJson(sampleJson());
    final Map<String, dynamic> encoded =
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>;
    final Recipe copy = Recipe.fromJson(encoded);

    expect(copy.id, original.id);
    expect(copy.name, original.name);
    expect(copy.ingredients, original.ingredients);
    expect(copy.servings, original.servings);
  });

  test('missing fields fall back to safe defaults instead of crashing', () {
    final Recipe recipe = Recipe.fromJson(<String, dynamic>{});

    expect(recipe.id, 0);
    expect(recipe.name, 'Untitled recipe');
    expect(recipe.rating, 0);
    expect(recipe.ingredients, isEmpty);
  });
}

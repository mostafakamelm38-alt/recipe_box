/// A single recipe returned by DummyJSON.
///
/// `fromJson` converts the JSON map into a Recipe, `toJson` does the opposite
/// (we need it to save favorites in shared_preferences).
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisine,
    required this.rating,
    required this.reviewCount,
    required this.ingredients,
    required this.instructions,
    required this.tags,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.caloriesPerServing,
    required this.mealType,
  });

  final int id;
  final String name;

  /// Full image URL, for example https://cdn.dummyjson.com/recipe-images/1.webp
  final String image;
  final String cuisine;
  final double rating;
  final int reviewCount;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> tags;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty;
  final int caloriesPerServing;
  final List<String> mealType;

  /// JSON -> object. Every field is read defensively, so one missing or
  /// wrongly typed key can never crash the whole screen.
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Untitled recipe',
      image: (json['image'] as String?) ?? '',
      cuisine: (json['cuisine'] as String?) ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      ingredients: _stringList(json['ingredients']),
      instructions: _stringList(json['instructions']),
      tags: _stringList(json['tags']),
      prepTimeMinutes: (json['prepTimeMinutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (json['cookTimeMinutes'] as num?)?.toInt() ?? 0,
      servings: (json['servings'] as num?)?.toInt() ?? 0,
      difficulty: (json['difficulty'] as String?) ?? 'Easy',
      caloriesPerServing: (json['caloriesPerServing'] as num?)?.toInt() ?? 0,
      mealType: _stringList(json['mealType']),
    );
  }

  /// Object -> JSON. We need this to save favorites locally.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'image': image,
      'cuisine': cuisine,
      'rating': rating,
      'reviewCount': reviewCount,
      'ingredients': ingredients,
      'instructions': instructions,
      'tags': tags,
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'servings': servings,
      'difficulty': difficulty,
      'caloriesPerServing': caloriesPerServing,
      'mealType': mealType,
    };
  }

  /// 4.634 -> "4.6"
  String get ratingText => rating.toStringAsFixed(1);

  /// Prep + cooking time, the number the user really cares about.
  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value.map((Object? item) => item.toString()).toList();
    }
    return <String>[];
  }
}

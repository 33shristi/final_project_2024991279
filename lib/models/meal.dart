class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;
}

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var index = 1; index <= 20; index++) {
      final name = (json['strIngredient$index'] as String?)?.trim() ?? '';
      if (name.isNotEmpty) {
        final measure = (json['strMeasure$index'] as String?)?.trim() ?? '';
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return Meal(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnailUrl: json['strMealThumb'] as String? ?? '',
      category: (json['strCategory'] as String?)?.trim() ?? '',
      area: (json['strArea'] as String?)?.trim() ?? '',
      instructions: (json['strInstructions'] as String?)?.trim() ?? '',
      ingredients: List.unmodifiable(ingredients),
    );
  }

  final String id;
  final String name;
  final String thumbnailUrl;
  final String category;
  final String area;
  final String instructions;
  final List<Ingredient> ingredients;
}

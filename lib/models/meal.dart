class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnailUrl: json['strMealThumb'] as String? ?? '',
    );
  }

  final String id;
  final String name;
  final String thumbnailUrl;
}

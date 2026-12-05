class Category {
  const Category({required this.name, required this.thumbnailUrl});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      name: json['strCategory'] as String,
      thumbnailUrl: json['strCategoryThumb'] as String? ?? '',
    );
  }

  final String name;
  final String thumbnailUrl;
}

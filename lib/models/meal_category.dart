/// Categoria de receita retornada pelo endpoint categories.php.
class MealCategory {
  final String id;
  final String name;
  final String thumbUrl;
  final String description;

  const MealCategory({
    required this.id,
    required this.name,
    required this.thumbUrl,
    required this.description,
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory']?.toString() ?? '',
      thumbUrl: json['strCategoryThumb']?.toString() ?? '',
      description: json['strCategoryDescription']?.toString() ?? '',
    );
  }
}

/// Resumo de uma receita (usado nas listas).
/// Os endpoints filter.php e search.php trazem pelo menos estes campos.
class MealSummary {
  final String id;
  final String name;
  final String thumbUrl;

  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbUrl,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      thumbUrl: json['strMealThumb']?.toString() ?? '',
    );
  }
}

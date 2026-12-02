import '../models/meal_category.dart';
import '../models/meal_detail.dart';
import '../models/meal_summary.dart';
import '../models/meals_query.dart';
import '../services/meal_api_service.dart';

/// Converte o JSON do service em models.
/// Os ViewModels só conversam com o repository.
class MealRepository {
  final MealApiService _service;

  MealRepository({MealApiService? service})
    : _service = service ?? MealApiService();

  Future<List<MealCategory>> getCategories() async {
    final json = await _service.fetchCategories();
    final list = json['categories'];
    if (list is! List) return [];
    return list
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> getMeals(MealsQuery query) async {
    final json = await switch (query.type) {
      MealsQueryType.category => _service.filterByCategory(query.value),
      MealsQueryType.name => _service.searchByName(query.value),
      // A API usa "_" no lugar de espaço (ex.: chicken_breast).
      MealsQueryType.ingredient => _service.filterByIngredient(
        query.value.trim().toLowerCase().replaceAll(' ', '_'),
      ),
    };

    // Quando não encontra nada, a API devolve {"meals": null}.
    final list = json['meals'];
    if (list is! List) return [];
    return list
        .map((item) => MealSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<MealDetail?> getMealDetail(String id) async {
    final json = await _service.lookupById(id);
    final list = json['meals'];
    if (list is! List || list.isEmpty) return null;
    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }
}

import '../models/community_recipe.dart';
import '../services/community_recipe_service.dart';

/// Converte os dados do service em models para os ViewModels.
class CommunityRecipeRepository {
  final CommunityRecipeService _service;

  CommunityRecipeRepository({CommunityRecipeService? service})
    : _service = service ?? CommunityRecipeService();

  Future<List<CommunityRecipe>> getRecipes() async {
    final rows = await _service.fetchRecipes();
    return rows.map(CommunityRecipe.fromMap).toList();
  }

  Future<void> createRecipe(CommunityRecipe recipe) {
    return _service.createRecipe(recipe.toMap());
  }

  Future<void> updateRecipe(CommunityRecipe recipe) {
    return _service.updateRecipe(recipe.id, recipe.toMap());
  }

  Future<void> deleteRecipe(String id) {
    return _service.deleteRecipe(id);
  }
}

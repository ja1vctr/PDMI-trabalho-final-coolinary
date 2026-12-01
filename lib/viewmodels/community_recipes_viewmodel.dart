import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/community_recipe.dart';
import '../repositories/community_recipe_repository.dart';
import 'view_state.dart';

/// Estado e acoes da lista compartilhada de receitas.
class CommunityRecipesViewModel extends ChangeNotifier {
  final CommunityRecipeRepository _repository;

  CommunityRecipesViewModel({CommunityRecipeRepository? repository})
    : _repository = repository ?? CommunityRecipeRepository();

  ViewState _state = ViewState.loading;
  List<CommunityRecipe> _recipes = [];
  String _errorMessage = '';
  bool _deleting = false;
  String _categoryFilter = '';

  ViewState get state => _state;
  List<CommunityRecipe> get recipes => _recipes;
  String get errorMessage => _errorMessage;
  bool get deleting => _deleting;
  String get categoryFilter => _categoryFilter;
  bool get hasCategoryFilter => _categoryFilter.isNotEmpty;

  Future<void> applyCategoryFilter(String category) async {
    _categoryFilter = category.trim();
    await loadRecipes();
  }

  Future<void> clearCategoryFilter() async {
    if (_categoryFilter.isEmpty) return;
    _categoryFilter = '';
    await loadRecipes();
  }

  Future<void> loadRecipes() async {
    _state = ViewState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _recipes = await _repository.getRecipes(category: _categoryFilter);
      _state = _recipes.isEmpty ? ViewState.empty : ViewState.success;
    } on PostgrestException catch (e) {
      debugPrint('Erro do Supabase ao carregar receitas: ${e.message}');
      _errorMessage = 'Não foi possível carregar as receitas: ${e.message}';
      _state = ViewState.error;
    } catch (e) {
      debugPrint('Erro inesperado ao carregar receitas: $e');
      _errorMessage = 'Nao foi possivel carregar as receitas da comunidade.';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  /// Retorna null em caso de sucesso ou uma mensagem para a View exibir.
  Future<String?> deleteRecipe(String id) async {
    if (_deleting) return 'Aguarde a exclusao atual.';

    _deleting = true;
    notifyListeners();

    try {
      await _repository.deleteRecipe(id);
      _recipes.removeWhere((recipe) => recipe.id == id);
      if (_recipes.isEmpty) _state = ViewState.empty;
      return null;
    } on PostgrestException catch (e) {
      debugPrint('Erro do Supabase ao excluir receita: ${e.message}');
      return 'Não foi possível excluir: ${e.message}';
    } catch (e) {
      debugPrint('Erro inesperado ao excluir receita: $e');
      return 'Nao foi possivel excluir a receita. Tente novamente.';
    } finally {
      _deleting = false;
      notifyListeners();
    }
  }
}

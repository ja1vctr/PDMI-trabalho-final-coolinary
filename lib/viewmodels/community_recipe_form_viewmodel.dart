import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/community_recipe.dart';
import '../repositories/community_recipe_repository.dart';

/// Controla o cadastro e a edicao de uma receita comunitaria.
class CommunityRecipeFormViewModel extends ChangeNotifier {
  final CommunityRecipeRepository _repository;

  CommunityRecipeFormViewModel({CommunityRecipeRepository? repository})
    : _repository = repository ?? CommunityRecipeRepository();

  bool _saving = false;
  String _errorMessage = '';

  bool get saving => _saving;
  String get errorMessage => _errorMessage;

  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe $fieldName.';
    }
    return null;
  }

  Future<bool> save({
    String? id,
    required String name,
    required String category,
    required String ingredients,
    required String instructions,
  }) async {
    if (_saving) return false;

    _saving = true;
    _errorMessage = '';
    notifyListeners();

    final recipe = CommunityRecipe(
      id: id ?? '',
      name: name.trim(),
      category: category.trim(),
      ingredients: ingredients.trim(),
      instructions: instructions.trim(),
    );

    try {
      if (id == null) {
        await _repository.createRecipe(recipe);
      } else {
        await _repository.updateRecipe(recipe);
      }
      return true;
    } on PostgrestException catch (e) {
      debugPrint('Erro do Supabase ao salvar receita: ${e.message}');
      _errorMessage = 'Não foi possível salvar: ${e.message}';
      return false;
    } catch (e) {
      debugPrint('Erro inesperado ao salvar receita: $e');
      _errorMessage = 'Não foi possível salvar a receita. Tente novamente.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}

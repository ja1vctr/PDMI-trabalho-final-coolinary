import 'package:flutter/foundation.dart';

import '../models/culinary_glossary.dart';
import '../models/meal_category.dart';
import '../repositories/meal_repository.dart';
import 'friendly_errors.dart';
import 'view_state.dart';

class CategoriesViewModel extends ChangeNotifier {
  final MealRepository _repository;

  CategoriesViewModel({MealRepository? repository})
    : _repository = repository ?? MealRepository();

  ViewState _state = ViewState.loading;
  List<MealCategory> _categories = [];
  String _errorMessage = '';
  String _categoryFilter = '';

  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  String get categoryFilter => _categoryFilter;
  bool get hasCategoryFilter => _categoryFilter.isNotEmpty;

  List<MealCategory> get categories {
    if (_categoryFilter.isEmpty) return _categories;

    // Aceita o nome em inglês ou em português, com ou sem acento.
    final filter = CulinaryGlossary.normalize(_categoryFilter);
    return _categories.where((category) {
      final english = CulinaryGlossary.normalize(category.name);
      final portuguese = CulinaryGlossary.normalize(labelFor(category));
      return english.contains(filter) || portuguese.contains(filter);
    }).toList();
  }

  String labelFor(MealCategory category) =>
      CulinaryGlossary.categoryName(category.name);

  String descriptionFor(MealCategory category) =>
      CulinaryGlossary.categoryDescription(category.name) ??
      category.description;

  void filterCategories(String value) {
    _categoryFilter = value.trim();
    notifyListeners();
  }

  void clearCategoryFilter() {
    if (_categoryFilter.isEmpty) return;
    _categoryFilter = '';
    notifyListeners();
  }

  Future<void> loadCategories() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      _categories = await _repository.getCategories();
      _state = _categories.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = FriendlyErrors.connection('as categorias');
      _state = ViewState.error;
    }
    notifyListeners();
  }
}

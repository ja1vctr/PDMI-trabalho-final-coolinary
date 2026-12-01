import 'package:flutter/foundation.dart';

import '../models/meal_category.dart';
import '../repositories/meal_repository.dart';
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

    final filter = _categoryFilter.toLowerCase();
    return _categories
        .where((category) => category.name.toLowerCase().contains(filter))
        .toList();
  }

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
      _errorMessage =
          'Não foi possível carregar as categorias. Verifique sua conexão.';
      _state = ViewState.error;
    }
    notifyListeners();
  }
}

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

  ViewState get state => _state;
  List<MealCategory> get categories => _categories;
  String get errorMessage => _errorMessage;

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

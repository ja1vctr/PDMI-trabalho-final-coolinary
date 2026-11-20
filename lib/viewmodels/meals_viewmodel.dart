import 'package:flutter/foundation.dart';

import '../models/meal_summary.dart';
import '../models/meals_query.dart';
import '../repositories/meal_repository.dart';
import 'view_state.dart';

class MealsViewModel extends ChangeNotifier {
  final MealRepository _repository;
  final MealsQuery query;

  MealsViewModel({required this.query, MealRepository? repository})
      : _repository = repository ?? MealRepository();

  ViewState _state = ViewState.loading;
  List<MealSummary> _meals = [];
  String _errorMessage = '';

  ViewState get state => _state;
  List<MealSummary> get meals => _meals;
  String get errorMessage => _errorMessage;

  Future<void> loadMeals() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      _meals = await _repository.getMeals(query);
      _state = _meals.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage =
          'Não foi possível carregar as receitas. Verifique sua conexão.';
      _state = ViewState.error;
    }
    notifyListeners();
  }
}

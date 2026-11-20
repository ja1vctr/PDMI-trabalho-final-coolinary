import 'package:flutter/foundation.dart';

import '../models/meal_detail.dart';
import '../repositories/meal_repository.dart';
import 'view_state.dart';

class MealDetailViewModel extends ChangeNotifier {
  final MealRepository _repository;
  final String mealId;

  MealDetailViewModel({required this.mealId, MealRepository? repository})
      : _repository = repository ?? MealRepository();

  ViewState _state = ViewState.loading;
  MealDetail? _meal;
  String _errorMessage = '';

  ViewState get state => _state;
  MealDetail? get meal => _meal;
  String get errorMessage => _errorMessage;

  Future<void> loadDetail() async {
    _state = ViewState.loading;
    notifyListeners();

    try {
      _meal = await _repository.getMealDetail(mealId);
      _state = _meal == null ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage =
          'Não foi possível carregar a receita. Verifique sua conexão.';
      _state = ViewState.error;
    }
    notifyListeners();
  }
}

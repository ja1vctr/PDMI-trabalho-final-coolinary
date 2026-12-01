import 'package:flutter/foundation.dart';

import '../models/meal_summary.dart';
import '../models/meals_query.dart';
import '../repositories/meal_repository.dart';
import 'view_state.dart';

/// Controla tanto o formulario de busca quanto os resultados da lista.
class MealsViewModel extends ChangeNotifier {
  static final RegExp _onlyLetters = RegExp(r'^[a-zA-ZÀ-ÿ\s]+$');

  final MealRepository _repository;

  MealsQuery? _query;
  MealsQueryType _selectedType;

  MealsViewModel({MealsQuery? initialQuery, MealRepository? repository})
    : _repository = repository ?? MealRepository(),
      _query = initialQuery,
      _selectedType = initialQuery?.type ?? MealsQueryType.name;

  ViewState _state = ViewState.empty;
  List<MealSummary> _meals = [];
  String _errorMessage = '';

  final List<MealsQueryType> searchTypes = const [
    MealsQueryType.name,
    MealsQueryType.ingredient,
    MealsQueryType.category,
  ];

  ViewState get state => _state;
  List<MealSummary> get meals => _meals;
  String get errorMessage => _errorMessage;
  MealsQuery? get query => _query;
  bool get hasQuery => _query != null;
  MealsQueryType get selectedType => _selectedType;

  String labelFor(MealsQueryType type) => switch (type) {
    MealsQueryType.name => 'Nome da receita',
    MealsQueryType.ingredient => 'Ingrediente principal',
    MealsQueryType.category => 'Categoria',
  };

  String get termHelper => switch (_selectedType) {
    MealsQueryType.name => 'Ex.: chicken, beef, pasta',
    MealsQueryType.ingredient => 'Ex.: chicken, tomato, garlic',
    MealsQueryType.category => 'Ex.: Beef, Chicken, Dessert',
  };

  void selectType(MealsQueryType? type) {
    if (type == null || type == _selectedType) return;
    _selectedType = type;
    notifyListeners();
  }

  String? validateTerm(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Digite o que deseja buscar.';
    if (text.length < 3) return 'Digite pelo menos 3 letras.';
    if (!_onlyLetters.hasMatch(text)) return 'Use apenas letras e espaços.';
    return null;
  }

  Future<void> loadInitial() async {
    if (_query != null) await loadMeals();
  }

  Future<void> search(String term) async {
    _query = MealsQuery(type: _selectedType, value: term.trim());
    await loadMeals();
  }

  Future<void> loadMeals() async {
    final currentQuery = _query;
    if (currentQuery == null) return;

    _state = ViewState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _meals = await _repository.getMeals(currentQuery);
      _state = _meals.isEmpty ? ViewState.empty : ViewState.success;
    } catch (_) {
      _errorMessage =
          'Não foi possível carregar as receitas. Verifique sua conexão.';
      _state = ViewState.error;
    }
    notifyListeners();
  }
}

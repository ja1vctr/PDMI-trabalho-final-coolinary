import 'package:flutter/foundation.dart';

import '../models/meals_query.dart';

/// Regras do formulário de busca (validação e montagem da consulta).
class SearchViewModel extends ChangeNotifier {
  static final RegExp _onlyLetters = RegExp(r'^[a-zA-ZÀ-ÿ\s]+$');

  /// Opções do campo "Tipo de busca".
  final List<MealsQueryType> searchTypes = const [
    MealsQueryType.name,
    MealsQueryType.ingredient,
  ];

  MealsQueryType? _selectedType;
  MealsQueryType? get selectedType => _selectedType;

  String labelFor(MealsQueryType type) => switch (type) {
        MealsQueryType.name => 'Nome da receita',
        MealsQueryType.ingredient => 'Ingrediente principal',
        MealsQueryType.category => 'Categoria',
      };

  void selectType(MealsQueryType? type) {
    _selectedType = type;
    notifyListeners();
  }

  String? validateType(MealsQueryType? value) {
    if (value == null) return 'Escolha o tipo de busca.';
    return null;
  }

  String? validateTerm(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Digite o que deseja buscar.';
    if (text.length < 3) return 'Digite pelo menos 3 letras.';
    if (!_onlyLetters.hasMatch(text)) return 'Use apenas letras e espaços.';
    return null;
  }

  /// Só deve ser chamado depois que o formulário for validado.
  MealsQuery buildQuery(String term) {
    return MealsQuery(type: _selectedType!, value: term.trim());
  }
}

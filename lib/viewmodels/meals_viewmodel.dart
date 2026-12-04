import 'package:flutter/foundation.dart';

import '../models/culinary_glossary.dart';
import '../models/meal_summary.dart';
import '../models/meals_query.dart';
import '../models/recent_search.dart';
import '../repositories/meal_repository.dart';
import '../services/search_history_service.dart';
import '../services/translation_service.dart';
import 'friendly_errors.dart';
import 'view_state.dart';

/// Controla tanto o formulario de busca quanto os resultados da lista.
class MealsViewModel extends ChangeNotifier {
  static final RegExp _onlyLetters = RegExp(r'^[a-zA-ZÀ-ÿ\s]+$');

  final MealRepository _repository;
  final Translator _translator;
  final SearchHistory _history;

  /// Quantas buscas recentes ficam visíveis (poucas, para não poluir).
  static const maxRecent = 6;

  MealsQuery? _query;
  MealsQueryType _selectedType;

  /// O que a pessoa escreveu (em português), para mostrar no título.
  String? _searchLabel;

  MealsViewModel({
    MealsQuery? initialQuery,
    MealRepository? repository,
    Translator? translator,
    SearchHistory? history,
  }) : _repository = repository ?? MealRepository(),
       _translator = translator ?? TranslationService.instance,
       _history = history ?? const PrefsSearchHistory(),
       _query = initialQuery,
       _selectedType = initialQuery?.type ?? MealsQueryType.name;

  ViewState _state = ViewState.empty;
  List<MealSummary> _meals = [];
  Map<String, String> _translatedNames = {};
  String _errorMessage = '';
  String _loadingMessage = 'Buscando receitas...';
  bool _disposed = false;
  List<RecentSearch> _recent = [];

  /// Buscas anteriores, da mais nova para a mais antiga.
  List<RecentSearch> get recentSearches => List.unmodifiable(_recent);

  /// Texto do atalho de uma busca recente, sempre em português.
  String recentLabel(RecentSearch search) =>
      search.type == MealsQueryType.category
      ? categoryLabel(search.term)
      : search.term;

  final List<MealsQueryType> searchTypes = const [
    MealsQueryType.name,
    MealsQueryType.ingredient,
    MealsQueryType.category,
  ];

  /// Categorias da TheMealDB (valor em inglês, rótulo via [categoryLabel]).
  List<String> get categoryOptions =>
      CulinaryGlossary.categories.keys.toList(growable: false);

  ViewState get state => _state;
  List<MealSummary> get meals => _meals;
  String get errorMessage => _errorMessage;
  String get loadingMessage => _loadingMessage;
  MealsQuery? get query => _query;
  bool get hasQuery => _query != null;
  MealsQueryType get selectedType => _selectedType;

  String categoryLabel(String category) =>
      CulinaryGlossary.categoryName(category);

  /// Nome do prato em português quando a tradução está disponível.
  String displayName(MealSummary meal) =>
      _translatedNames[meal.id] ?? meal.name;

  /// Título da tela, sempre em português.
  String get queryLabel {
    final current = _query;
    if (current == null) return 'Buscar receitas';
    if (_searchLabel != null) return _searchLabel!;
    return current.type == MealsQueryType.category
        ? categoryLabel(current.value)
        : current.value;
  }

  String get emptyMessage =>
      'Nenhuma receita encontrada para "$queryLabel". '
      'Tente outro termo ou escreva em inglês (ex.: chicken).';

  String labelFor(MealsQueryType type) => switch (type) {
    MealsQueryType.name => 'Nome da receita',
    MealsQueryType.ingredient => 'Ingrediente principal',
    MealsQueryType.category => 'Categoria',
  };

  /// Rótulo curto para o seletor de tipo de busca.
  String shortLabelFor(MealsQueryType type) => switch (type) {
    MealsQueryType.name => 'Nome',
    MealsQueryType.ingredient => 'Ingrediente',
    MealsQueryType.category => 'Categoria',
  };

  String get termHelper => switch (_selectedType) {
    MealsQueryType.name => 'Ex.: lasanha, bolo de chocolate, sopa',
    MealsQueryType.ingredient => 'Ex.: frango, tomate, alho',
    MealsQueryType.category => 'Escolha uma categoria da lista',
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
    _recent = await _history.load();
    _notify();
    if (_query != null) await loadMeals();
  }

  /// Repete uma busca recente com um toque.
  Future<void> searchRecent(RecentSearch search) async {
    _selectedType = search.type;
    await this.search(search.term);
  }

  Future<void> removeRecent(RecentSearch search) async {
    _recent = _recent.where((item) => !item.sameAs(search)).toList();
    _notify();
    await _history.save(_recent);
  }

  Future<void> clearRecent() async {
    _recent = [];
    _notify();
    await _history.save(_recent);
  }

  Future<void> _remember(RecentSearch search) async {
    _recent = [
      search,
      ..._recent.where((item) => !item.sameAs(search)),
    ].take(maxRecent).toList();
    await _history.save(_recent);
  }

  Future<void> search(String term) async {
    final typed = term.trim();
    final isCategory = _selectedType == MealsQueryType.category;

    // Português → termo que a TheMealDB entende (frango → chicken).
    final apiValue = isCategory
        ? typed
        : CulinaryGlossary.toApiSearchTerm(typed);

    _searchLabel = isCategory ? categoryLabel(typed) : typed;
    _query = MealsQuery(type: _selectedType, value: apiValue);
    await _remember(RecentSearch(type: _selectedType, term: typed));
    await loadMeals();
  }

  Future<void> loadMeals() async {
    final currentQuery = _query;
    if (currentQuery == null) return;

    _state = ViewState.loading;
    _loadingMessage = 'Buscando receitas...';
    _errorMessage = '';
    _notify();

    try {
      final meals = await _repository.getMeals(currentQuery);
      if (meals.isNotEmpty) {
        _loadingMessage = 'Traduzindo os nomes dos pratos...';
        _notify();
        _translatedNames = await _translateNames(meals);
      }
      _meals = meals;
      _state = _meals.isEmpty ? ViewState.empty : ViewState.success;
    } catch (_) {
      _errorMessage = FriendlyErrors.connection('as receitas');
      _state = ViewState.error;
    }
    _notify();
  }

  /// Se a tradução demorar ou falhar, a lista aparece com os nomes originais.
  Future<Map<String, String>> _translateNames(List<MealSummary> meals) async {
    try {
      final translated = await _translator
          .translateAll(meals.map((meal) => meal.name).toList())
          .timeout(const Duration(seconds: 8));
      return {
        for (var i = 0; i < meals.length; i++)
          if (translated[i] case final name? when name.isNotEmpty)
            meals[i].id: name,
      };
    } catch (_) {
      return {};
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

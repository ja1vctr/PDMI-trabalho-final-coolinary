import 'package:flutter/foundation.dart';

import '../models/culinary_glossary.dart';
import '../models/meal_detail.dart';
import '../repositories/meal_repository.dart';
import '../services/translation_service.dart';
import 'friendly_errors.dart';
import 'view_state.dart';

class MealDetailViewModel extends ChangeNotifier {
  final MealRepository _repository;
  final Translator _translator;
  final String mealId;

  MealDetailViewModel({
    required this.mealId,
    MealRepository? repository,
    Translator? translator,
  }) : _repository = repository ?? MealRepository(),
       _translator = translator ?? TranslationService.instance;

  ViewState _state = ViewState.loading;
  MealDetail? _original;
  MealDetail? _translated;
  bool _showOriginal = false;
  String _errorMessage = '';
  String _loadingMessage = 'Buscando a receita...';
  bool _disposed = false;

  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  String get loadingMessage => _loadingMessage;

  /// A receita exibida: traduzida, a não ser que a pessoa peça o original.
  MealDetail? get meal =>
      (!_showOriginal && _translated != null) ? _translated : _original;

  bool get hasTranslation => _translated != null;
  bool get showingTranslation => hasTranslation && !_showOriginal;

  /// A tradução automática falhou (sem internet ou limite diário).
  bool get translationUnavailable => _original != null && _translated == null;

  String get categoryLabel {
    final category = _original?.category ?? '';
    return showingTranslation
        ? CulinaryGlossary.categoryName(category)
        : category;
  }

  String get areaLabel {
    final area = _original?.area ?? '';
    return showingTranslation ? CulinaryGlossary.areaName(area) : area;
  }

  void toggleOriginal() {
    _showOriginal = !_showOriginal;
    _notify();
  }

  Future<void> loadDetail() async {
    _state = ViewState.loading;
    _loadingMessage = 'Buscando a receita...';
    _notify();

    try {
      _original = await _repository.getMealDetail(mealId);
      final original = _original;
      if (original != null) {
        _loadingMessage = 'Traduzindo para o português...';
        _notify();
        _translated = await _translate(original);
      }
      _state = _original == null ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = FriendlyErrors.connection('a receita');
      _state = ViewState.error;
    }
    _notify();
  }

  Future<MealDetail?> _translate(MealDetail meal) async {
    try {
      final results = await Future.wait([
        _translator.translate(meal.name),
        _translator.translate(meal.ingredients.join('\n')),
        _translator.translate(meal.instructions),
      ]).timeout(const Duration(seconds: 15));

      final [name, ingredients, instructions] = results;
      if (name == null || instructions == null) return null;

      // Se as linhas de ingredientes não baterem, mantém as originais.
      final ingredientLines = ingredients?.split('\n');
      final sameCount = ingredientLines?.length == meal.ingredients.length;

      return MealDetail(
        id: meal.id,
        name: name,
        category: meal.category,
        area: meal.area,
        instructions: instructions,
        thumbUrl: meal.thumbUrl,
        ingredients: sameCount ? ingredientLines! : meal.ingredients,
      );
    } catch (_) {
      return null;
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

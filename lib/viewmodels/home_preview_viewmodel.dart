import 'package:flutter/foundation.dart';

import '../models/meals_query.dart';
import '../repositories/meal_repository.dart';

/// Fotos de pratos exibidas dentro dos botões da tela inicial.
class HomePreviewViewModel extends ChangeNotifier {
  static const _perCard = 8;

  final MealRepository _repository;
  bool _disposed = false;

  HomePreviewViewModel({MealRepository? repository})
    : _repository = repository ?? MealRepository();

  List<String> _categories = [];
  List<String> _search = [];
  List<String> _community = [];

  /// Fotos das categorias da TheMealDB.
  List<String> get categoryImages => _categories;

  /// Pratos variados para "Buscar receita".
  List<String> get searchImages => _search;

  /// Pratos caseiros para "Receitas da comunidade".
  List<String> get communityImages => _community;

  Future<void> load() async {
    // Cada botão carrega sozinho: se um falhar, os outros continuam.
    await Future.wait([
      _safe(() async {
        final categories = await _repository.getCategories();
        _categories = categories
            .map((category) => category.thumbUrl)
            .where((url) => url.isNotEmpty)
            .take(_perCard)
            .toList();
      }),
      _safe(() async {
        _search = await _mealImages(['Pasta', 'Seafood', 'Chicken']);
      }),
      _safe(() async {
        _community = await _mealImages(['Dessert', 'Breakfast']);
      }),
    ]);
  }

  Future<List<String>> _mealImages(List<String> categories) async {
    final lists = await Future.wait(
      categories.map(
        (category) => _repository.getMeals(
          MealsQuery(type: MealsQueryType.category, value: category),
        ),
      ),
    );
    final perCategory = (_perCard / categories.length).ceil();
    // Intercala as categorias para variar as fotos.
    final images = <String>[];
    for (var i = 0; i < perCategory; i++) {
      for (final meals in lists) {
        if (i < meals.length && meals[i].thumbUrl.isNotEmpty) {
          // "/small" pede a miniatura de 250 px: carrega bem mais rápido.
          images.add('${meals[i].thumbUrl}/small');
        }
      }
    }
    return images.take(_perCard).toList();
  }

  Future<void> _safe(Future<void> Function() task) async {
    try {
      await task();
      if (!_disposed) notifyListeners();
    } catch (_) {
      // Sem prévia: o botão continua funcionando normalmente.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

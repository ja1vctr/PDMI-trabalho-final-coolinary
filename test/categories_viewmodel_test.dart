import 'package:app_receitas/models/meal_category.dart';
import 'package:app_receitas/repositories/meal_repository.dart';
import 'package:app_receitas/viewmodels/categories_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMealRepository extends MealRepository {
  @override
  Future<List<MealCategory>> getCategories() async {
    return const [
      MealCategory(
        id: '1',
        name: 'Beef',
        thumbUrl: '',
        description: 'Beef recipes',
      ),
      MealCategory(
        id: '2',
        name: 'Dessert',
        thumbUrl: '',
        description: 'Dessert recipes',
      ),
    ];
  }
}

void main() {
  test('Filtra categorias sem diferenciar maiusculas de minusculas', () async {
    final viewModel = CategoriesViewModel(repository: _FakeMealRepository());
    await viewModel.loadCategories();

    viewModel.filterCategories('DES');

    expect(viewModel.categories, hasLength(1));
    expect(viewModel.categories.single.name, 'Dessert');
    expect(viewModel.hasCategoryFilter, isTrue);
  });

  test('Retorna lista vazia quando o filtro nao tem correspondencia', () async {
    final viewModel = CategoriesViewModel(repository: _FakeMealRepository());
    await viewModel.loadCategories();

    viewModel.filterCategories('vegetariana');

    expect(viewModel.categories, isEmpty);
  });

  test('Limpar o filtro restaura todas as categorias', () async {
    final viewModel = CategoriesViewModel(repository: _FakeMealRepository());
    await viewModel.loadCategories();

    viewModel.filterCategories('des');
    viewModel.clearCategoryFilter();

    expect(viewModel.categories, hasLength(2));
    expect(viewModel.hasCategoryFilter, isFalse);
  });
}

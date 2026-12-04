import 'package:app_receitas/models/meal_summary.dart';
import 'package:app_receitas/models/meals_query.dart';
import 'package:app_receitas/repositories/meal_repository.dart';
import 'package:app_receitas/services/search_history_service.dart';
import 'package:app_receitas/services/translation_service.dart';
import 'package:app_receitas/viewmodels/meals_viewmodel.dart';
import 'package:app_receitas/viewmodels/view_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// ViewModel sem tradução automática, para os testes não usarem a internet.
MealsViewModel _viewModel(MealRepository repository) => MealsViewModel(
  repository: repository,
  translator: const NoopTranslator(),
  history: MemorySearchHistory(),
);

class _FakeMealRepository extends MealRepository {
  MealsQuery? lastQuery;
  int calls = 0;
  List<MealSummary> result = [];

  @override
  Future<List<MealSummary>> getMeals(MealsQuery query) async {
    calls++;
    lastQuery = query;
    return result;
  }
}

void main() {
  test('Nao consulta a API quando a tela abre sem uma query inicial', () async {
    final repository = _FakeMealRepository();
    final viewModel = _viewModel(repository);

    await viewModel.loadInitial();

    expect(viewModel.hasQuery, isFalse);
    expect(viewModel.state, ViewState.empty);
    expect(repository.calls, 0);
  });

  test('Oferece nome, ingrediente e categoria como tipos de busca', () {
    final viewModel = _viewModel(_FakeMealRepository());

    expect(viewModel.searchTypes, contains(MealsQueryType.name));
    expect(viewModel.searchTypes, contains(MealsQueryType.ingredient));
    expect(viewModel.searchTypes, contains(MealsQueryType.category));
    expect(viewModel.labelFor(MealsQueryType.category), 'Categoria');
  });

  test('search monta a query e consulta o repository', () async {
    final repository = _FakeMealRepository();
    final viewModel = _viewModel(repository);

    viewModel.selectType(MealsQueryType.category);
    await viewModel.search('  Beef  ');

    expect(repository.calls, 1);
    expect(repository.lastQuery?.type, MealsQueryType.category);
    expect(repository.lastQuery?.value, 'Beef');
    expect(viewModel.hasQuery, isTrue);
  });

  test('Apresenta resultados retornados pelo repository', () async {
    final repository = _FakeMealRepository()
      ..result = [const MealSummary(id: '1', name: 'Chicken', thumbUrl: '')];
    final viewModel = _viewModel(repository);

    await viewModel.search('chicken');

    expect(viewModel.state, ViewState.success);
    expect(viewModel.meals.single.name, 'Chicken');
  });

  test('Valida o termo antes de permitir a busca', () {
    final viewModel = _viewModel(_FakeMealRepository());

    expect(viewModel.validateTerm(''), isNotNull);
    expect(viewModel.validateTerm('ab'), isNotNull);
    expect(viewModel.validateTerm('beef123'), isNotNull);
    expect(viewModel.validateTerm('beef'), isNull);
    expect(viewModel.validateTerm('chicken breast'), isNull);
  });

  test('Guarda as buscas recentes sem repetir e permite limpar', () async {
    final viewModel = _viewModel(_FakeMealRepository());

    await viewModel.search('frango');
    await viewModel.search('bolo');
    await viewModel.search('Frango');

    expect(viewModel.recentSearches.map((r) => r.term), ['Frango', 'bolo']);

    await viewModel.clearRecent();
    expect(viewModel.recentSearches, isEmpty);
  });

  test('Busca em português chega em inglês na API', () async {
    final repository = _FakeMealRepository();
    final viewModel = _viewModel(repository);

    await viewModel.search('bolo de chocolate');

    expect(repository.lastQuery?.value, 'chocolate cake');
    expect(viewModel.queryLabel, 'bolo de chocolate');
  });
}

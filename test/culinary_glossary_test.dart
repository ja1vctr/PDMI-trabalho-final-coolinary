import 'package:app_receitas/models/culinary_glossary.dart';
import 'package:app_receitas/models/meal_detail.dart';
import 'package:app_receitas/repositories/meal_repository.dart';
import 'package:app_receitas/services/translation_service.dart';
import 'package:app_receitas/viewmodels/meal_detail_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDetailRepository extends MealRepository {
  @override
  Future<MealDetail?> getMealDetail(String id) async => const MealDetail(
    id: '1',
    name: 'Chocolate Cake',
    category: 'Dessert',
    area: 'British',
    instructions: 'Mix.\nBake.',
    thumbUrl: '',
    ingredients: ['2 eggs', '100g sugar'],
  );
}

/// Tradutor previsível: coloca "PT:" na frente de cada linha.
class _FakeTranslator implements Translator {
  @override
  Future<String?> translate(String text) async =>
      text.split('\n').map((line) => 'PT:$line').join('\n');

  @override
  Future<List<String?>> translateAll(List<String> texts) async =>
      texts.map((text) => 'PT:$text').toList();
}

void main() {
  group('Busca em português', () {
    test('Traduz ingredientes comuns para o termo da API', () {
      expect(CulinaryGlossary.toApiSearchTerm('Frango'), 'chicken');
      expect(
        CulinaryGlossary.toApiSearchTerm('peito de frango'),
        'chicken breast',
      );
      expect(CulinaryGlossary.toApiSearchTerm('camarão'), 'prawns');
    });

    test('Inverte "prato de sabor" para a ordem do inglês', () {
      expect(
        CulinaryGlossary.toApiSearchTerm('bolo de chocolate'),
        'chocolate cake',
      );
      expect(CulinaryGlossary.toApiSearchTerm('torta de maçã'), 'apple pie');
    });

    test('Mantém termos já escritos em inglês', () {
      expect(CulinaryGlossary.toApiSearchTerm('lasagne'), 'lasagne');
    });

    test('Traduz categorias e culinárias da TheMealDB', () {
      expect(CulinaryGlossary.categoryName('Dessert'), 'Sobremesas');
      expect(CulinaryGlossary.areaName('Italian'), 'Italiana');
      expect(CulinaryGlossary.categoryName('Nova'), 'Nova');
    });
  });

  group('Detalhe traduzido', () {
    test('Mostra a tradução e permite voltar ao original', () async {
      final viewModel = MealDetailViewModel(
        mealId: '1',
        repository: _FakeDetailRepository(),
        translator: _FakeTranslator(),
      );
      await viewModel.loadDetail();

      expect(viewModel.showingTranslation, isTrue);
      expect(viewModel.meal!.name, 'PT:Chocolate Cake');
      expect(viewModel.meal!.ingredients, ['PT:2 eggs', 'PT:100g sugar']);
      expect(viewModel.categoryLabel, 'Sobremesas');

      viewModel.toggleOriginal();
      expect(viewModel.meal!.name, 'Chocolate Cake');
      expect(viewModel.categoryLabel, 'Dessert');
    });

    test('Sem tradução, mostra o original e avisa', () async {
      final viewModel = MealDetailViewModel(
        mealId: '1',
        repository: _FakeDetailRepository(),
        translator: const NoopTranslator(),
      );
      await viewModel.loadDetail();

      expect(viewModel.translationUnavailable, isTrue);
      expect(viewModel.meal!.name, 'Chocolate Cake');
    });
  });
}

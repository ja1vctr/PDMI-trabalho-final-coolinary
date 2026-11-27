import 'package:app_receitas/models/community_recipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CommunityRecipe', () {
    test('fromMap converte os campos do Supabase', () {
      final recipe = CommunityRecipe.fromMap({
        'id': 'abc-123',
        'name': 'Bolo de cenoura',
        'category': 'Sobremesas',
        'ingredients': 'Cenoura, ovos e farinha',
        'instructions': 'Misturar e assar',
        'created_at': '2026-11-27T12:00:00.000Z',
      });

      expect(recipe.id, 'abc-123');
      expect(recipe.name, 'Bolo de cenoura');
      expect(recipe.category, 'Sobremesas');
      expect(recipe.ingredients, 'Cenoura, ovos e farinha');
      expect(recipe.instructions, 'Misturar e assar');
      expect(recipe.createdAt, isNotNull);
    });

    test('toMap envia somente os campos editaveis', () {
      const recipe = CommunityRecipe(
        id: 'abc-123',
        name: 'Bolo de cenoura',
        category: 'Sobremesas',
        ingredients: 'Cenoura, ovos e farinha',
        instructions: 'Misturar e assar',
      );

      expect(recipe.toMap(), {
        'name': 'Bolo de cenoura',
        'category': 'Sobremesas',
        'ingredients': 'Cenoura, ovos e farinha',
        'instructions': 'Misturar e assar',
      });
      expect(recipe.toMap().containsKey('id'), isFalse);
      expect(recipe.toMap().containsKey('created_at'), isFalse);
    });
  });
}

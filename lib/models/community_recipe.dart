/// Receita compartilhada por todos os usuarios autenticados.
class CommunityRecipe {
  final String id;
  final String name;
  final String category;
  final String ingredients;
  final String instructions;
  final DateTime? createdAt;

  const CommunityRecipe({
    this.id = '',
    required this.name,
    required this.category,
    required this.ingredients,
    required this.instructions,
    this.createdAt,
  });

  factory CommunityRecipe.fromMap(Map<String, dynamic> map) {
    return CommunityRecipe(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      ingredients: map['ingredients']?.toString() ?? '',
      instructions: map['instructions']?.toString() ?? '',
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? ''),
    );
  }

  /// Dados enviados no cadastro e na edicao. ID e data ficam com o banco.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'ingredients': ingredients,
      'instructions': instructions,
    };
  }
}

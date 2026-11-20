/// Tipos de consulta de receitas que o app faz na API.
enum MealsQueryType { category, name, ingredient }

/// Representa "o que" a tela de lista deve buscar.
class MealsQuery {
  final MealsQueryType type;
  final String value;

  const MealsQuery({required this.type, required this.value});

  String get title => switch (type) {
        MealsQueryType.category => 'Categoria: $value',
        MealsQueryType.name => 'Busca: $value',
        MealsQueryType.ingredient => 'Ingrediente: $value',
      };
}

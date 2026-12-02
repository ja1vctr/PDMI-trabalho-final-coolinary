/// Categorias pré-definidas das receitas da comunidade.
///
/// O mesmo conjunto aparece no cadastro e no filtro. Assim a pessoa escolhe
/// em vez de digitar (reconhecimento em vez de memorização) e o filtro
/// sempre encontra o que foi cadastrado.
abstract final class CommunityCategories {
  static const List<String> all = [
    'Café da manhã',
    'Entradas',
    'Saladas',
    'Sopas e caldos',
    'Massas',
    'Carnes',
    'Aves',
    'Peixes e frutos do mar',
    'Vegetariano',
    'Vegano',
    'Acompanhamentos',
    'Lanches',
    'Bolos e tortas',
    'Sobremesas',
    'Bebidas',
    'Outros',
  ];

  /// Opções para um campo que já tem [current] salvo (receitas antigas podem
  /// ter categorias digitadas à mão antes da lista existir).
  static List<String> optionsIncluding(String current) {
    final value = current.trim();
    if (value.isEmpty || all.contains(value)) return all;
    return [value, ...all];
  }
}

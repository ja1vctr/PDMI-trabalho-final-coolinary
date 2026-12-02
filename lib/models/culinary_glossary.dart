/// Dicionário culinário local (offline) inglês ⇄ português.
///
/// A TheMealDB só fala inglês. Tudo que é fixo na API (categorias, países,
/// ingredientes comuns) é traduzido aqui, sem depender de internet. Nomes de
/// pratos e modo de preparo vão para a tradução automática.
abstract final class CulinaryGlossary {
  /// As 14 categorias da TheMealDB: nome e descrição curta em português.
  static const Map<String, ({String name, String description})> categories = {
    'Beef': (
      name: 'Carne bovina',
      description: 'Bifes, assados, ensopados e hambúrgueres para quem ama carne vermelha.',
    ),
    'Breakfast': (
      name: 'Café da manhã',
      description:
          'Ovos, panquecas e receitas para começar o dia bem alimentado.',
    ),
    'Chicken': (
      name: 'Frango',
      description: 'A ave mais versátil da cozinha: assada, frita, grelhada ou ao molho.',
    ),
    'Dessert': (
      name: 'Sobremesas',
      description:
          'Bolos, tortas, cremes e doces para fechar a refeição com carinho.',
    ),
    'Goat': (
      name: 'Cabrito',
      description:
          'Carne de cabra e cabrito, comum em pratos da África, Ásia e Caribe.',
    ),
    'Lamb': (
      name: 'Cordeiro',
      description: 'Carne macia e saborosa, perfeita para assados e curries.',
    ),
    'Miscellaneous': (
      name: 'Diversos',
      description: 'Receitas que não cabem em uma categoria só.',
    ),
    'Pasta': (
      name: 'Massas',
      description:
          'Espaguete, lasanha, nhoque e outras massas com molhos variados.',
    ),
    'Pork': (
      name: 'Carne suína',
      description: 'Lombo, costelinha, bacon e outros cortes de porco.',
    ),
    'Seafood': (
      name: 'Peixes e frutos do mar',
      description: 'Peixes, camarões, mariscos e sabores do mar.',
    ),
    'Side': (
      name: 'Acompanhamentos',
      description:
          'Arroz, batatas, legumes e tudo que acompanha o prato principal.',
    ),
    'Starter': (
      name: 'Entradas',
      description: 'Petiscos e pratos leves para abrir o apetite.',
    ),
    'Vegan': (
      name: 'Vegano',
      description: 'Receitas sem nenhum ingrediente de origem animal.',
    ),
    'Vegetarian': (
      name: 'Vegetariano',
      description: 'Pratos sem carne, cheios de legumes, grãos e queijos.',
    ),
  };

  /// Culinárias (países) da TheMealDB.
  static const Map<String, String> areas = {
    'Algerian': 'Argelina',
    'American': 'Americana',
    'Argentinian': 'Argentina',
    'Australian': 'Australiana',
    'British': 'Britânica',
    'Canadian': 'Canadense',
    'Chinese': 'Chinesa',
    'Croatian': 'Croata',
    'Dutch': 'Holandesa',
    'Egyptian': 'Egípcia',
    'Filipino': 'Filipina',
    'French': 'Francesa',
    'Greek': 'Grega',
    'Indian': 'Indiana',
    'Irish': 'Irlandesa',
    'Italian': 'Italiana',
    'Jamaican': 'Jamaicana',
    'Japanese': 'Japonesa',
    'Kenyan': 'Queniana',
    'Malaysian': 'Malaia',
    'Mexican': 'Mexicana',
    'Moroccan': 'Marroquina',
    'Norwegian': 'Norueguesa',
    'Polish': 'Polonesa',
    'Portuguese': 'Portuguesa',
    'Russian': 'Russa',
    'Saudi Arabian': 'Saudita',
    'Slovakian': 'Eslovaca',
    'Spanish': 'Espanhola',
    'Syrian': 'Síria',
    'Thai': 'Tailandesa',
    'Tunisian': 'Tunisiana',
    'Turkish': 'Turca',
    'Ukrainian': 'Ucraniana',
    'Uruguayan': 'Uruguaia',
    'Venezulan': 'Venezuelana',
    'Vietnamese': 'Vietnamita',
    'Unknown': 'Desconhecida',
  };

  /// Termos em português que a pessoa pode digitar ou ditar na busca,
  /// com o equivalente que a TheMealDB entende. Chaves sem acento.
  static const Map<String, String> _searchTerms = {
    // Proteínas
    'frango': 'chicken',
    'galinha': 'chicken',
    'peito de frango': 'chicken breast',
    'carne': 'beef', 'carne bovina': 'beef', 'boi': 'beef',
    'carne moida': 'minced beef', 'porco': 'pork', 'carne suina': 'pork',
    'bacon': 'bacon', 'presunto': 'ham', 'linguica': 'sausages',
    'salsicha': 'sausages', 'cordeiro': 'lamb', 'cabrito': 'goat',
    'cabra': 'goat', 'peixe': 'fish', 'salmao': 'salmon', 'atum': 'tuna',
    'bacalhau': 'cod', 'camarao': 'prawns', 'camaroes': 'prawns',
    'lula': 'squid', 'mexilhao': 'mussels', 'ovo': 'egg', 'ovos': 'eggs',
    'peru': 'turkey', 'pato': 'duck', 'tofu': 'tofu',
    // Massas e grãos
    'massa': 'pasta', 'macarrao': 'pasta', 'espaguete': 'spaghetti',
    'lasanha': 'lasagne', 'nhoque': 'gnocchi', 'arroz': 'rice',
    'feijao': 'beans', 'lentilha': 'lentils', 'grao de bico': 'chickpeas',
    'pao': 'bread', 'farinha': 'flour', 'aveia': 'oats', 'milho': 'corn',
    'cuscuz': 'couscous', 'risoto': 'risotto', 'quinoa': 'quinoa',
    // Legumes e verduras
    'batata': 'potatoes',
    'batatas': 'potatoes',
    'batata doce': 'sweet potatoes',
    'tomate': 'tomato', 'tomates': 'tomatoes', 'cebola': 'onion',
    'alho': 'garlic', 'cenoura': 'carrots', 'cogumelo': 'mushrooms',
    'cogumelos': 'mushrooms', 'espinafre': 'spinach', 'brocolis': 'broccoli',
    'abobora': 'pumpkin', 'abobrinha': 'courgettes', 'berinjela': 'aubergine',
    'pimentao': 'pepper', 'pimenta': 'chilli', 'repolho': 'cabbage',
    'alface': 'lettuce', 'pepino': 'cucumber', 'ervilha': 'peas',
    'couve flor': 'cauliflower', 'gengibre': 'ginger', 'abacate': 'avocado',
    // Laticínios
    'queijo': 'cheese', 'leite': 'milk', 'manteiga': 'butter',
    'creme de leite': 'cream', 'iogurte': 'yogurt', 'mussarela': 'mozzarella',
    'parmesao': 'parmesan',
    // Frutas e doces
    'limao': 'lemon', 'laranja': 'orange', 'maca': 'apple', 'banana': 'banana',
    'morango': 'strawberries',
    'morangos': 'strawberries',
    'chocolate': 'chocolate',
    'acucar': 'sugar', 'mel': 'honey', 'coco': 'coconut', 'canela': 'cinnamon',
    'amendoim': 'peanut', 'nozes': 'walnuts', 'amendoas': 'almonds',
    'abacaxi': 'pineapple', 'manga': 'mango', 'pera': 'pear', 'uva': 'grapes',
    // Pratos
    'bolo': 'cake', 'torta': 'pie', 'sopa': 'soup', 'salada': 'salad',
    'pudim': 'pudding', 'panqueca': 'pancakes', 'panquecas': 'pancakes',
    'hamburguer': 'burger', 'pizza': 'pizza', 'ensopado': 'stew',
    'curry': 'curry', 'biscoito': 'biscuits', 'cookies': 'cookies',
    'sanduiche': 'sandwich', 'omelete': 'omelette', 'frito': 'fried',
    'assado': 'roast', 'grelhado': 'grilled', 'molho': 'sauce',
  };

  /// Nome da categoria em português (ou o original, se for desconhecida).
  static String categoryName(String english) =>
      categories[english]?.name ?? english;

  static String? categoryDescription(String english) =>
      categories[english]?.description;

  static String areaName(String english) => areas[english] ?? english;

  /// Converte o que a pessoa escreveu em português para o termo da API.
  ///
  /// Tenta a frase inteira e depois palavra por palavra. Palavras
  /// desconhecidas (ou já em inglês) seguem como foram escritas.
  static String toApiSearchTerm(String text) {
    final normalized = normalize(text);
    if (normalized.isEmpty) return text.trim();

    final whole = _searchTerms[normalized];
    if (whole != null) return whole;

    // "bolo de chocolate" → "chocolate cake": o inglês inverte a ordem.
    final parts = normalized.split(RegExp(r' (?:de|da|do|com) '));
    if (parts.length == 2) {
      final dish = _searchTerms[parts[0]];
      final flavor = _searchTerms[parts[1]];
      if (dish != null && flavor != null) return '$flavor $dish';
    }

    const connectors = {'de', 'da', 'do', 'com', 'e'};
    final words = normalized
        .split(' ')
        .where((word) => !connectors.contains(word))
        .map((word) => _searchTerms[word] ?? word);
    return words.join(' ');
  }

  /// Minúsculas, sem acentos e com espaços simples. Útil para comparar.
  static String normalize(String text) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final buffer = StringBuffer();
    for (final char in text.toLowerCase().trim().split('')) {
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
  }
}

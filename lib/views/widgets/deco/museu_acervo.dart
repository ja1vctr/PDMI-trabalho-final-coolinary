// Gerado a partir da curadoria em D:\Inspirations\Coolinary
// (redimensionadas para 640 px no lado maior e convertidas para WebP).

/// Uma obra do acervo do "museu" que decora o fundo da tela inicial.
class Obra {
  const Obra(this.arquivo, this.titulo, this.proporcao);

  final String arquivo;

  /// Nome mostrado na plaquinha, como nos museus.
  final String titulo;

  /// Largura / altura da imagem.
  final double proporcao;

  String get asset => 'assets/museu/$arquivo.webp';
}

const acervo = <Obra>[
  Obra('brasil', 'Brasil', 1.232),
  Obra('seja-queer', 'Seja queer, seja herói', 1.000),
  Obra('agua-de-coco', 'Água de coco', 0.800),
  Obra('america-do-sul', 'América do Sul', 0.844),
  Obra('araras', 'Araras', 1.257),
  Obra('cacau', 'Cacau', 0.802),
  Obra('caramelo', 'Vira-lata caramelo', 1.000),
  Obra('cadeiras', 'Cadeiras no quintal', 0.800),
  Obra('caipirinha', 'Caipirinha', 0.667),
  Obra('caranguejos', 'Caranguejos', 0.800),
  Obra('carcara', 'Carcará', 0.891),
  Obra('cerejas', 'Cerejas', 0.696),
  Obra('ladeira', 'Ladeira colorida', 0.741),
  Obra('cocos', 'Cocos', 0.667),
  Obra('colheita', 'Colheita', 0.667),
  Obra('copacabana', 'Calçadão de Copacabana', 0.853),
  Obra('frutas', 'Frutas tropicais', 0.900),
  Obra('gata', 'Gata de turbante', 0.748),
  Obra('goiaba', 'Goiaba', 0.739),
  Obra('kiwi', 'Kiwi', 0.676),
  Obra('lichias', 'Lichias', 0.667),
  Obra('mamao', 'Mamão', 0.800),
  Obra('mangueira', 'Mangueira', 1.270),
  Obra('maracuja', 'Maracujá', 0.706),
  Obra('mirtilos', 'Mirtilos', 0.989),
  Obra('pastel', 'Pastel de feira', 0.667),
  Obra('pescador', 'Pescador', 0.998),
  Obra('pimentas', 'Pimentas', 0.562),
  Obra('pitaya', 'Pitaya', 0.562),
  Obra('misto-quente', 'Misto quente e café', 0.800),
  Obra('quiabo', 'Quem come quiabo', 1.183),
  Obra('romas', 'Romãs', 0.562),
  Obra('salsichinhas', 'Salsichinhas', 0.734),
  Obra('sardinhas', 'Sardinhas', 0.991),
  Obra('tomates', 'Tomates-cereja', 0.589),
  Obra('tucano', 'Tucano', 0.667),
  Obra('horta', 'Horta', 0.605),
  Obra('iemanja', 'Iemanjá', 0.562),
];

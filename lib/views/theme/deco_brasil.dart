import 'package:material_ui/material_ui.dart';

/// Identidade "Art Déco Brasil" da tela de entrada.
///
/// Mistura o Art Déco (verde profundo + ouro, linhas geométricas) com
/// brasilidades: azulejos portugueses azuis, cerâmica de barro, folhagens
/// tropicais recortadas e as ondas do calçadão de Copacabana.
abstract final class DecoColors {
  // Fundos.
  static const mata = Color(0xFF223229); // verde profundo do pôster
  static const mataEscura = Color(0xFF17221C); // vinheta
  static const papel = Color(0xFFF5EDE0); // creme do formulário
  static const creme = Color(0xFFEBDCC5);

  // Ouro Art Déco. Sobre [mata]: ouro 5,6:1 e ouroClaro 8:1 (WCAG AA).
  static const ouro = Color(0xFFC9A24D);
  static const ouroClaro = Color(0xFFE2C47A);

  /// Ouro escurecido para linhas sobre o papel creme.
  static const ouroVelho = Color(0xFFA8833A);

  // Terra e barro.
  static const terracota = Color(0xFF7E3717); // 7,4:1 sobre o papel
  static const barro = Color(0xFFB85A2A);
  static const caramelo = Color(0xFFC98A3E);
  static const cacau = Color(0xFF3F1816);
  static const oliva = Color(0xFF5D6737);

  // Azulejo.
  static const azulejoFundo = Color(0xFFE3C28A);
  static const azulCobalto = Color(0xFF1F4597);
  static const azulClaro = Color(0xFF7D97D6);

  // Texto secundário sobre o papel: 8,7:1.
  static const tinta = Color(0xFF4A4038);
}

abstract final class DecoFonts {
  /// Geométrica e fina, típica dos letreiros Art Déco. Só em títulos grandes.
  static const display = 'PoiretOne';

  /// Sans geométrica para sobretítulos e botões em caixa alta.
  static const label = 'JosefinSans';

  /// A fonte variável precisa do eixo "wght" explícito.
  static TextStyle labelStyle({
    double size = 13,
    double weight = 600,
    double spacing = 3,
    Color color = DecoColors.ouro,
  }) => TextStyle(
    fontFamily: label,
    fontSize: size,
    fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
    fontVariations: [FontVariation.weight(weight)],
    letterSpacing: spacing,
    color: color,
    height: 1.3,
  );

  /// Título em Poiret One. A fonte é fina: o "traço fantasma" (sombra sem
  /// desfoque) engrossa o desenho e melhora a leitura sem trocar a fonte.
  static TextStyle titleStyle({
    double size = 22,
    Color color = DecoColors.mata,
  }) => TextStyle(
    fontFamily: display,
    fontSize: size,
    height: 1.15,
    color: color,
    shadows: [Shadow(color: color, blurRadius: 0.4)],
  );
}

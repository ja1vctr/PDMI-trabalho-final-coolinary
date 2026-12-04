import 'package:material_ui/material_ui.dart';

import 'deco/museu_holografico.dart';

/// Moldura comum das telas internas: o "museu holográfico" ao fundo (o mesmo
/// da tela inicial) e o conteúdo numa coluna centralizada.
///
/// Em telas largas, a coluna tem no máximo [maxContentWidth] e fica no
/// centro; as obras ocupam as alas laterais. No celular, o conteúdo usa a
/// largura toda e as obras ficam bem apagadas atrás dele.
class ResponsiveSafeArea extends StatelessWidget {
  static const double maxContentWidth = 760;

  final Widget child;

  /// Desliga o museu (ex.: telas que precisam de fundo neutro).
  final bool museu;

  const ResponsiveSafeArea({super.key, required this.child, this.museu = true});

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: child,
        ),
      ),
    );
    if (!museu) return content;

    return Stack(
      children: [
        const Positioned.fill(
          child: MuseuHolografico(
            contentWidth: maxContentWidth,
            intensidade: 0.42,
          ),
        ),
        Positioned.fill(child: content),
      ],
    );
  }
}

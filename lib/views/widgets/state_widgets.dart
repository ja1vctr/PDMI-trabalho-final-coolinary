import 'package:material_ui/material_ui.dart';

import '../theme/deco_brasil.dart';
import 'deco/deco_ornaments.dart';

/// Estado "carregando": mãe e filha cozinhando juntas, para passar a ideia de
/// culinária feita em família enquanto o conteúdo chega.
class LoadingStateWidget extends StatelessWidget {
  /// Diz o que está acontecendo (visibilidade do status do sistema).
  final String message;

  const LoadingStateWidget({
    super.key,
    this.message = 'Preparando tudo com carinho...',
  });

  @override
  Widget build(BuildContext context) {
    // Quem pede "reduzir movimento" no sistema vê uma ilustração parada.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // A ilustração vira um quadro do museu.
            SizedBox(
              width: 176,
              height: 176,
              child: DecoPhotoFrame(
                color: DecoColors.ouro,
                child: ColoredBox(
                  color: Colors.white,
                  child: reduceMotion
                      ? const Icon(
                          Icons.soup_kitchen,
                          size: 72,
                          color: DecoColors.terracota,
                          semanticLabel: 'Ilustração de uma panela',
                        )
                      : Image.asset(
                          'assets/loading_family_cooking.gif',
                          fit: BoxFit.contain,
                          semanticLabel:
                              'Ilustração animada: uma mãe corta legumes '
                              'enquanto a filha mexe a massa em uma tigela',
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                // Plaquinha de museu.
                decoration: const ShapeDecoration(
                  color: DecoColors.papel,
                  shape: DecoNotchBorder(notch: 6, innerLine: false),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: DecoColors.mata,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: DecoFonts.labelStyle(
                          size: 14,
                          spacing: 0.6,
                          color: DecoColors.mata,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quantos resultados a lista tem (visibilidade do status do sistema).
/// Pensado para os fundos escuros das telas de lista.
class ResultCount extends StatelessWidget {
  final int count;
  final String singular;
  final String plural;

  const ResultCount({
    super.key,
    required this.count,
    required this.singular,
    required this.plural,
  });

  @override
  Widget build(BuildContext context) {
    final noun = count == 1 ? singular : plural;
    final found = count == 1 ? 'encontrada' : 'encontradas';
    return Semantics(
      liveRegion: true,
      child: DecoSectionTitle('$count $noun $found', size: 11.5),
    );
  }
}

/// Estado "vazio".
class EmptyStateWidget extends StatelessWidget {
  final String message;

  /// Mantido por compatibilidade: o tema Art Déco usa sempre ouro e creme
  /// sobre o fundo escuro do museu.
  final Color? foregroundColor;

  const EmptyStateWidget({
    super.key,
    required this.message,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        // liveRegion: leitores de tela anunciam a mensagem quando ela aparece.
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.search_off,
                  size: 56,
                  color: DecoColors.ouroClaro,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: DecoFonts.labelStyle(
                    size: 16,
                    weight: 500,
                    spacing: 0.4,
                    color: DecoColors.papel,
                  ).copyWith(height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Estado "erro", com botão para tentar de novo.
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  /// Mantido por compatibilidade (veja [EmptyStateWidget.foregroundColor]).
  final Color? foregroundColor;

  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.error_outline,
                size: 56,
                // Coral claro: legível sobre o verde escuro do fundo.
                color: Color(0xFFF2A38F),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: DecoFonts.labelStyle(
                    size: 16,
                    weight: 500,
                    spacing: 0.4,
                    color: DecoColors.papel,
                  ).copyWith(height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Miniatura emoldurada (quadro de museu) de imagem da internet, com ícone caso a imagem falhe.
///
/// [semanticLabel] é a descrição lida por leitores de tela. Sem ela, a imagem
/// é tratada como decorativa e ignorada.
class NetworkThumb extends StatelessWidget {
  final String url;
  final double size;
  final String? semanticLabel;

  const NetworkThumb({
    super.key,
    required this.url,
    this.size = 56,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoPhotoFrame(
          child: url.isEmpty
              ? const Icon(Icons.restaurant, color: DecoColors.terracota)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  // Decodifica no tamanho da miniatura (menos memória).
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.restaurant, color: DecoColors.terracota),
                ),
        ),
      ),
    );
  }
}

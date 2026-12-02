import 'package:material_ui/material_ui.dart';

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
    final theme = Theme.of(context);
    // Quem pede "reduzir movimento" no sistema vê uma ilustração parada.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 168,
              height: 168,
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipOval(
                child: reduceMotion
                    ? Icon(
                        Icons.soup_kitchen,
                        size: 72,
                        color: theme.colorScheme.primary,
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
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurface,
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
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          '$count $noun $found',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Estado "vazio".
class EmptyStateWidget extends StatelessWidget {
  final String message;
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
                child: Icon(Icons.search_off, size: 64, color: foregroundColor),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: foregroundColor),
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
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: foregroundColor),
              ),
            ),
            const SizedBox(height: 16),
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

/// Miniatura circular de imagem da internet, com ícone caso a imagem falhe.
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
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: url.isEmpty
              ? const Icon(Icons.restaurant)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.restaurant),
                ),
        ),
      ),
    );
  }
}

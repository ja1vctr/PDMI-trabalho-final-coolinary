import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Botão de navegação da tela inicial com uma "vitrine" de pratos.
///
/// Em repouso mostra uma foto discreta à direita. Ao passar o mouse, focar
/// pelo teclado (Tab) ou pressionar, as fotos se alternam dentro dos limites
/// do botão. O lado do texto fica sempre sólido, então a leitura não é
/// prejudicada.
class PreviewNavCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> images;
  final VoidCallback onTap;

  const PreviewNavCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.images,
    required this.onTap,
  });

  @override
  State<PreviewNavCard> createState() => _PreviewNavCardState();
}

class _PreviewNavCardState extends State<PreviewNavCard> {
  static const _interval = Duration(milliseconds: 1100);

  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  int _index = 0;
  Timer? _timer;

  bool get _active => _hovered || _focused || _pressed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precache();
  }

  @override
  void didUpdateWidget(covariant PreviewNavCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images != widget.images) {
      _index = 0;
      _precache();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Baixa as fotos antes do hover para a troca ser instantânea.
  void _precache() {
    for (final url in widget.images) {
      precacheImage(NetworkImage(url), context, onError: (_, _) {});
    }
  }

  void _update({bool? hovered, bool? focused, bool? pressed}) {
    setState(() {
      _hovered = hovered ?? _hovered;
      _focused = focused ?? _focused;
      _pressed = pressed ?? _pressed;
    });

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_active && widget.images.length > 1 && !reduceMotion) {
      _timer ??= Timer.periodic(_interval, (_) {
        if (!mounted) return;
        setState(() => _index = (_index + 1) % widget.images.length);
      });
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final images = widget.images;
    final surface = theme.cardTheme.color ?? scheme.surfaceContainerLow;

    return AnimatedScale(
      scale: _active && !reduceMotion ? 1.02 : 1,
      duration: const Duration(milliseconds: 180),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        elevation: _active ? 10 : 4,
        color: surface,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (value) => _update(hovered: value),
          onFocusChange: (value) => _update(focused: value),
          onHighlightChanged: (value) => _update(pressed: value),
          child: SizedBox(
            height: 92,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Vitrine de fotos (decorativa: o leitor de tela lê o texto).
                if (images.isNotEmpty)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 0,
                    width: 190,
                    child: ExcludeSemantics(
                      child: AnimatedOpacity(
                        opacity: _active ? 1 : 0.55,
                        duration: const Duration(milliseconds: 220),
                        child: AnimatedSwitcher(
                          duration: Duration(
                            milliseconds: reduceMotion ? 0 : 450,
                          ),
                          child: Image.network(
                            images[_index % images.length],
                            key: ValueKey(_index % images.length),
                            fit: BoxFit.cover,
                            width: 190,
                            height: double.infinity,
                            errorBuilder: (_, _, _) => const SizedBox(),
                          ),
                        ),
                      ),
                    ),
                  ),
                // Degradê que protege o texto: fundo sólido à esquerda.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          surface,
                          surface,
                          surface.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.55, 0.85],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: AppColors.primary,
                        child: Icon(widget.icon),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Seta em pílula: sinaliza que o cartão leva a outra tela.
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: EdgeInsets.only(left: _active ? 12 : 8),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _active
                              ? AppColors.primary
                              : Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: _active ? Colors.white : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

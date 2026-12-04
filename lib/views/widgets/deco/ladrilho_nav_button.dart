import 'package:material_ui/material_ui.dart';

import '../../theme/deco_brasil.dart';
import 'azulejo_tile.dart';
import 'deco_ornaments.dart';

/// Botão de navegação da tela inicial no estilo da caixa de login:
/// papel creme, moldura dourada dupla com cantos em degrau (90°) e um
/// azulejo com o ícone da seção.
///
/// Ao passar o mouse, focar (Tab) ou pressionar, ele "acende": o fundo vira
/// o verde da mata e o texto fica dourado, como o botão ENTRAR.
class LadrilhoNavButton extends StatefulWidget {
  const LadrilhoNavButton({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.shortcut,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Atalho de teclado mostrado como dica (ex.: "Alt+1").
  final String? shortcut;

  @override
  State<LadrilhoNavButton> createState() => _LadrilhoNavButtonState();
}

class _LadrilhoNavButtonState extends State<LadrilhoNavButton> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _active => _hovered || _focused || _pressed;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final compact = MediaQuery.sizeOf(context).width < 480;
    final duration = Duration(milliseconds: reduceMotion ? 0 : 220);

    return Semantics(
      button: true,
      label: '${widget.title}. ${widget.subtitle}',
      excludeSemantics: true,
      child: AnimatedSlide(
        offset: _active && !reduceMotion
            ? const Offset(0, -0.025)
            : Offset.zero,
        duration: duration,
        curve: Curves.easeOut,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _active ? 1 : 0),
          duration: duration,
          curve: Curves.easeOut,
          builder: (context, t, _) {
            final fill = Color.lerp(DecoColors.papel, DecoColors.mata, t)!;
            final line = Color.lerp(
              DecoColors.ouroVelho,
              DecoColors.ouroClaro,
              t,
            )!;
            final titleColor = Color.lerp(
              DecoColors.mata,
              DecoColors.ouroClaro,
              t,
            )!;
            // Terracota sobre o papel (7,4:1); ouro claro sobre a mata.
            final shortcutColor = Color.lerp(
              DecoColors.terracota,
              DecoColors.ouroClaro,
              t,
            )!;
            final subtitleColor = Color.lerp(
              DecoColors.tinta,
              DecoColors.papel,
              t,
            )!;

            return Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onHover: (v) => setState(() => _hovered = v),
                onFocusChange: (v) => setState(() => _focused = v),
                onHighlightChanged: (v) => setState(() => _pressed = v),
                splashColor: DecoColors.ouro.withValues(alpha: 0.18),
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                customBorder: const RoundedRectangleBorder(),
                child: DecoratedBox(
                  // Anel de foco visível para quem navega pelo teclado.
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _focused
                          ? DecoColors.ouroClaro
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: DecoFrame(
                      color: line,
                      fill: fill,
                      notch: 10,
                      shadowColor: Colors.black,
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 18,
                        14,
                        compact ? 14 : 20,
                        14,
                      ),
                      child: Row(
                        children: [
                          AzulejoBadge(
                            icon: widget.icon,
                            size: compact ? 50 : 58,
                          ),
                          SizedBox(width: compact ? 14 : 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  style: TextStyle(
                                    fontFamily: DecoFonts.display,
                                    fontSize: compact ? 22 : 25,
                                    height: 1.1,
                                    color: titleColor,
                                    // A Poiret é fina: um traço fantasma
                                    // engrossa sem mudar a fonte.
                                    shadows: [
                                      Shadow(
                                        color: titleColor,
                                        blurRadius: 0.4,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: DecoFonts.labelStyle(
                                    size: 13.5,
                                    weight: 500,
                                    spacing: 0.4,
                                    color: subtitleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.shortcut != null && !compact) ...[
                            const SizedBox(width: 10),
                            Text(
                              widget.shortcut!.toUpperCase(),
                              style: DecoFonts.labelStyle(
                                size: 10,
                                spacing: 1.6,
                                color: shortcutColor,
                              ),
                            ),
                          ],
                          const SizedBox(width: 12),
                          DecoChevron(
                            color: line,
                            fill: Color.lerp(
                              Colors.transparent,
                              DecoColors.ouro,
                              t,
                            )!,
                            iconColor: Color.lerp(
                              DecoColors.terracota,
                              DecoColors.mataEscura,
                              t,
                            )!,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

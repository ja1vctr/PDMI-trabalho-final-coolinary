import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/deco_brasil.dart';

/// Chave do Navigator do app: o guia abre por cima de qualquer tela.
final appNavigatorKey = GlobalKey<NavigatorState>();

/// Deixa o guia de ajuda disponível em todas as telas:
/// um marcador de livro discreto na borda esquerda + atalho F1.
///
/// Use em `MaterialApp.builder`.
class HelpGuideHost extends StatefulWidget {
  final Widget child;

  const HelpGuideHost({super.key, required this.child});

  @override
  State<HelpGuideHost> createState() => _HelpGuideHostState();
}

class _HelpGuideHostState extends State<HelpGuideHost> {
  // O builder do MaterialApp fica acima do Navigator. Este Overlay próprio
  // permite usar Tooltip no marcador.
  late final OverlayEntry _entry = OverlayEntry(builder: _buildContent);
  bool _open = false;

  // O marcador só aparece depois do primeiro quadro. Se ele existir antes
  // do primeiro layout, o Flutter Web tenta ordená-lo no foco da página e
  // dispara a asserção "RenderBox was not laid out" (didChangeViewFocus).
  bool _ready = false;

  // F1 é escutado direto no teclado: funciona em qualquer tela sem precisar
  // de um Focus(autofocus) na raiz do app (que causava o mesmo erro).
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ready = true;
      _entry.markNeedsBuild();
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.f1) {
      return false;
    }
    _show();
    return true;
  }

  @override
  void didUpdateWidget(covariant HelpGuideHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry.markNeedsBuild();
  }

  Future<void> _show() async {
    final navigatorContext = appNavigatorKey.currentContext;
    if (_open || navigatorContext == null) return;
    _open = true;
    _entry.markNeedsBuild();
    await showDialog<void>(
      context: navigatorContext,
      barrierLabel: 'Fechar guia',
      builder: (_) => const HelpGuideDialog(),
    );
    if (!mounted) return;
    _open = false;
    _entry.markNeedsBuild();
  }

  Widget _buildContent(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_ready && !_open)
          Align(
            alignment: const Alignment(-1, 0.45),
            child: _BookmarkTab(onTap: _show),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}

/// Fitinha de marcador saindo da borda esquerda. Fica meio transparente e
/// ganha cor ao passar o mouse ou receber foco do teclado.
class _BookmarkTab extends StatefulWidget {
  final VoidCallback onTap;

  const _BookmarkTab({required this.onTap});

  @override
  State<_BookmarkTab> createState() => _BookmarkTabState();
}

class _BookmarkTabState extends State<_BookmarkTab> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Tooltip(
      message: 'Guia da Casa Cuia (F1)',
      preferBelow: false,
      child: Semantics(
        button: true,
        label: 'Abrir guia de ajuda',
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: (value) => setState(() => _active = value),
            onFocusChange: (value) => setState(() => _active = value),
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              width: _active ? 44 : 34,
              height: 48,
              decoration: BoxDecoration(
                color: _active ? DecoColors.mata : DecoColors.mataEscura,
                // Marcador de livro Art Déco: cantos retos e filete dourado.
                border: Border.all(
                  color: _active ? DecoColors.ouroClaro : DecoColors.ouro,
                  width: _active ? 1.6 : 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(1, 2),
                  ),
                ],
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 7),
              child: const Icon(
                Icons.menu_book_rounded,
                color: DecoColors.ouroClaro,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Um capítulo (página) do guia.
class _Chapter {
  final IconData icon;
  final String title;
  final List<String> tips;

  const _Chapter(this.icon, this.title, this.tips);
}

const _chapters = [
  _Chapter(Icons.waving_hand_outlined, 'Bem-vindo à Casa Cuia', [
    'Este livrinho mora no marcador verde e dourado na borda esquerda da tela. '
        'Abra quando quiser, em qualquer tela.',
    'No teclado: F1 abre o guia, as setas para os lados viram as páginas '
        'e Esc fecha.',
    'Tudo o que você fizer pode ser desfeito ou cancelado. Pode explorar '
        'sem medo!',
  ]),
  _Chapter(Icons.login, 'Entrar na conta', [
    'Use "Continuar com Google" ou seu e-mail e senha.',
    'O olhinho no campo de senha mostra o que você digitou, para conferir '
        'antes de entrar.',
    '"Manter-me conectado" evita pedir a senha de novo neste aparelho.',
  ]),
  _Chapter(Icons.search, 'Buscar receitas', [
    'Escolha buscar por Nome, Ingrediente ou Categoria.',
    'Pode escrever em português: "bolo de chocolate", "frango", "arroz". '
        'O app traduz a busca para você.',
    'Suas últimas buscas aparecem como etiquetas: toque para repetir. '
        'O X limpa o campo.',
  ]),
  _Chapter(Icons.soup_kitchen, 'Categorias', [
    'Veja os pratos agrupados: Carne, Frango, Sobremesas, Massas e outros.',
    'Use o campo de busca, na moldura dourada do topo, para filtrar a lista.',
    'Toque numa categoria para ver todas as receitas dela.',
  ]),
  _Chapter(Icons.people_alt_outlined, 'Receitas da comunidade', [
    '"Nova receita" abre o formulário. Salvar e Cancelar ficam no fim.',
    'Saiu sem salvar? O app pergunta antes de descartar o que você escreveu.',
    'Excluiu sem querer? Toque em "Desfazer" no aviso logo abaixo.',
    'Filtre a lista pela categoria no topo.',
  ]),
  _Chapter(Icons.mic_none, 'Falar e ouvir', [
    'Toque no microfone de um campo e fale: o texto aparece sozinho. '
        'Toque de novo para parar.',
    'Na receita, "Ouvir receita" lê os ingredientes e o modo de preparo em '
        'voz alta.',
    'O ditado funciona melhor no Chrome ou Edge e precisa da permissão do '
        'microfone.',
  ]),
  _Chapter(Icons.translate, 'Tradução automática', [
    'As receitas do catálogo vêm em inglês e o app traduz para o português.',
    'Achou estranho? "Ver original" mostra o texto em inglês e '
        '"Ver em português" volta.',
    'Sem internet, a receita aparece no idioma original.',
  ]),
  _Chapter(Icons.keyboard_outlined, 'Atalhos de teclado', [
    'F1: abrir este guia.',
    'Alt+1, Alt+2, Alt+3 (tela inicial): Categorias, Buscar receita e '
        'Comunidade.',
    'Ctrl+K: ir para o campo de busca.',
    'Alt+N: nova receita da comunidade.',
    'Ctrl+S: salvar o formulário. Esc: fechar janelas.',
  ]),
  _Chapter(Icons.accessibility_new, 'Acessibilidade', [
    'Funciona com leitores de tela (TalkBack, VoiceOver, NVDA): as fotos '
        'têm descrição.',
    'Com "reduzir movimento" ligado no sistema, as animações param.',
    'Aumente o texto pelo zoom do navegador ou pelas configurações do '
        'celular: as telas se ajustam.',
  ]),
];

/// O guia em forma de livro aberto: duas páginas lado a lado em telas
/// largas, uma página por vez no celular.
class HelpGuideDialog extends StatefulWidget {
  const HelpGuideDialog({super.key});

  @override
  State<HelpGuideDialog> createState() => _HelpGuideDialogState();
}

class _HelpGuideDialogState extends State<HelpGuideDialog> {
  // Capa verde-mata com filete dourado; folhas de papel creme.
  static const _paper = DecoColors.papel;
  static const _cover = DecoColors.mata;

  /// Primeira página visível (em telas largas, sempre par).
  int _page = 0;

  int _step(bool wide) => wide ? 2 : 1;

  void _flip(int delta, bool wide) {
    final step = _step(wide);
    final next = _page + delta * step;
    if (next < 0 || next >= _chapters.length) return;
    setState(() => _page = next);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 760;
    // Ao girar a tela de estreita para larga, alinha numa página par.
    if (wide && _page.isOdd) _page--;

    final step = _step(wide);
    final last = _page + step >= _chapters.length;
    final shown = wide
        ? '${_page + 1}–${(_page + 2).clamp(1, _chapters.length)}'
        : '${_page + 1}';

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _flip(1, wide),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _flip(-1, wide),
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide ? 860 : 440,
              maxHeight: 500,
            ),
            // Capa do livro (borda marrom) com as folhas por dentro.
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _cover,
                border: Border.all(color: DecoColors.ouro, width: 1.4),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black38,
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ClipRect(
                  child: ColoredBox(
                    color: _paper,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _header(context),
                        Flexible(
                          child: wide
                              ? Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: _pageView(_page)),
                                    const _Spine(),
                                    Expanded(child: _pageView(_page + 1)),
                                  ],
                                )
                              : _pageView(_page),
                        ),
                        _footer(context, wide, last, shown),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 4, 0),
      child: Row(
        children: [
          const Icon(Icons.menu_book_rounded, color: DecoColors.terracota),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'GUIA DA CASA CUIA',
                style: DecoFonts.labelStyle(
                  size: 14,
                  spacing: 2.4,
                  color: DecoColors.terracota,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Fechar guia (Esc)',
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _pageView(int index) {
    if (index >= _chapters.length) {
      // Página em branco no fim do livro (número ímpar de capítulos).
      return const ExcludeSemantics(
        child: Center(
          child: Icon(Icons.restaurant, size: 48, color: Color(0x33A8833A)),
        ),
      );
    }
    final chapter = _chapters[index];
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Medalhão do capítulo: losango dourado, como nos ladrilhos.
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 38,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.rotate(
                        angle: 0.785398,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: DecoColors.creme,
                            border: Border.all(color: DecoColors.ouroVelho),
                          ),
                        ),
                      ),
                      Icon(chapter.icon, size: 18, color: DecoColors.terracota),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    chapter.title,
                    style: const TextStyle(
                      fontFamily: DecoFonts.display,
                      fontSize: 26,
                      height: 1.15,
                      color: DecoColors.mata,
                      shadows: [
                        Shadow(color: DecoColors.mata, blurRadius: 0.4),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final tip in chapter.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(
                    child: Padding(
                      padding: EdgeInsets.only(top: 7, right: 10),
                      child: Icon(
                        Icons.square,
                        size: 7,
                        color: DecoColors.ouroVelho,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, bool wide, bool last, String shown) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: _page == 0 ? null : () => _flip(-1, wide),
            icon: const Icon(Icons.chevron_left),
            label: const Text('Anterior'),
          ),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                'Página $shown de ${_chapters.length}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          if (last)
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            )
          else
            // Ícone à direita do texto, como "virar a página".
            TextButton.icon(
              onPressed: () => _flip(1, wide),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.chevron_right),
              label: const Text('Próxima'),
            ),
        ],
      ),
    );
  }
}

/// Lombada do livro entre as duas páginas.
class _Spine extends StatelessWidget {
  const _Spine();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: 18,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0x00000000),
                Color(0x29A8833A),
                Color(0x47A8833A),
                Color(0x29A8833A),
                Color(0x00000000),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

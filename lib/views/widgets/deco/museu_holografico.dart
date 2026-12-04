import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/deco_brasil.dart';
import 'museu_acervo.dart';

/// Fundo da tela inicial: uma galeria de museu com obras brasileiras em
/// molduras douradas. De tempos em tempos um quadro se dissolve e outro
/// "materializa" no lugar, com um brilho de holograma passando por ele.
///
/// Pensado para gastar pouco:
/// - as imagens são WebP pequenas (640 px) decodificadas no tamanho do quadro;
/// - só um quadro troca por vez, e cada um tem seu próprio RepaintBoundary;
/// - no desktop, a coluna central (onde fica o conteúdo) não recebe quadros;
/// - o relógio para quando a tela fica escondida (outra rota por cima) e
///   não existe se o sistema pedir "reduzir movimento".
class MuseuHolografico extends StatelessWidget {
  const MuseuHolografico({
    super.key,
    this.contentWidth = 560,
    this.intensidade = 0.62,
  });

  /// Largura da coluna de conteúdo que fica livre no centro (telas largas).
  final double contentWidth;

  /// Opacidade das obras nas alas. As telas internas usam menos, para a
  /// lista em primeiro plano ter mais destaque.
  final double intensidade;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, c) => _Galeria(
        size: c.biggest,
        contentWidth: contentWidth,
        intensidade: intensidade,
      ),
    ),
  );
}

/// Posição de um quadro na parede.
class _Vaga {
  const _Vaga(this.rect, this.proporcao, {required this.plaquinha});
  final Rect rect;
  final double proporcao;
  final bool plaquinha;
}

class _Galeria extends StatefulWidget {
  const _Galeria({
    required this.size,
    required this.contentWidth,
    required this.intensidade,
  });
  final Size size;
  final double contentWidth;
  final double intensidade;

  @override
  State<_Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<_Galeria> {
  static const _intervalo = Duration(milliseconds: 2600);

  /// Formatos das molduras, alternados para parecer um "salão" de museu.
  static const _formatos = [0.8, 1.0, 0.67, 1.25, 0.75, 0.9, 0.62, 1.15];

  final _rng = math.Random();
  List<_Vaga> _vagas = const [];
  List<int> _obraDaVaga = [];
  int _ultimaVaga = -1;
  Timer? _timer;
  bool _trocando = false;

  // Só vale abrir as alas se cada uma tiver espaço para ao menos um quadro.
  bool get _largo => widget.size.width >= widget.contentWidth + 380;

  @override
  void initState() {
    super.initState();
    _montar();
  }

  @override
  void didUpdateWidget(covariant _Galeria old) {
    super.didUpdateWidget(old);
    if (old.size != widget.size || old.contentWidth != widget.contentWidth) {
      _montar();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animar =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (animar) {
      _timer ??= Timer.periodic(_intervalo, (_) => _trocarUmQuadro());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Distribui as molduras em colunas desencontradas pela parede.
  void _montar() {
    final size = widget.size;
    if (size.isEmpty) return;
    final colAlvo = size.width < 600 ? 150.0 : 230.0;
    const gap = 18.0;

    // Em telas largas, o conteúdo ocupa o centro: as obras ficam nas
    // "alas" esquerda e direita, como num corredor de museu.
    final faixas = <(double, double)>[];
    if (_largo) {
      final livre = widget.contentWidth + 80;
      final ala = (size.width - livre) / 2;
      faixas.add((0, ala));
      faixas.add((size.width - ala, ala));
    } else {
      faixas.add((0, size.width));
    }

    final vagas = <_Vaga>[];
    var coluna = 0;
    for (final (inicio, largura) in faixas) {
      if (largura < 120) continue;
      final cols = math.max(1, (largura / colAlvo).round());
      final colW = largura / cols;
      for (var c = 0; c < cols; c++) {
        final w = colW - gap * 2;
        // Plaquinhas só nas alas do desktop: no celular competiriam com o texto.
        final plaquinha = _largo && w >= 140;
        final plaquinhaH = plaquinha ? 22.0 : 0.0;
        // Cada coluna começa numa altura diferente (parede "de salão").
        var y = -w * (coluna.isEven ? 0.25 : 0.7);
        var linha = 0;
        while (y < size.height) {
          final proporcao = _formatos[(coluna * 3 + linha) % _formatos.length];
          final h = w / proporcao;
          vagas.add(
            _Vaga(
              Rect.fromLTWH(inicio + c * colW + gap, y, w, h),
              proporcao,
              plaquinha: plaquinha,
            ),
          );
          y += h + plaquinhaH + gap * 1.6;
          linha++;
        }
        coluna++;
      }
    }

    _vagas = vagas;
    final usadas = <int>{};
    _obraDaVaga = [
      for (final vaga in vagas) _escolherObra(vaga.proporcao, usadas),
    ];
  }

  /// Sorteia uma obra que ainda não está na parede, preferindo as de formato
  /// parecido com a moldura (assim o recorte quase não corta a arte).
  int _escolherObra(double proporcao, Set<int> usadas) {
    final livres = [
      for (var i = 0; i < acervo.length; i++)
        if (!usadas.contains(i)) i,
    ];
    final pool = livres.isEmpty
        ? List.generate(acervo.length, (i) => i)
        : livres;
    pool.shuffle(_rng);
    final candidatas = pool.take(6).toList()
      ..sort(
        (a, b) => (acervo[a].proporcao - proporcao).abs().compareTo(
          (acervo[b].proporcao - proporcao).abs(),
        ),
      );
    final escolhida = candidatas.first;
    usadas.add(escolhida);
    return escolhida;
  }

  Future<void> _trocarUmQuadro() async {
    if (!mounted || _vagas.isEmpty || _trocando) return;
    var vaga = _rng.nextInt(_vagas.length);
    if (vaga == _ultimaVaga && _vagas.length > 1) {
      vaga = (vaga + 1) % _vagas.length;
    }
    _ultimaVaga = vaga;
    final obra = _escolherObra(_vagas[vaga].proporcao, _obraDaVaga.toSet());

    // Decodifica antes de trocar: o quadro nunca fica vazio no meio do fade.
    _trocando = true;
    final largura =
        (_vagas[vaga].rect.width * MediaQuery.devicePixelRatioOf(context))
            .round();
    await precacheImage(
      ResizeImage(AssetImage(acervo[obra].asset), width: largura),
      context,
      onError: (_, _) {},
    );
    _trocando = false;
    if (!mounted || vaga >= _obraDaVaga.length) return;
    setState(() => _obraDaVaga[vaga] = obra);
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: DecoColors.mataEscura)),
        for (var i = 0; i < _vagas.length; i++)
          Positioned.fromRect(
            rect: Rect.fromLTWH(
              _vagas[i].rect.left,
              _vagas[i].rect.top,
              _vagas[i].rect.width,
              _vagas[i].rect.height + (_vagas[i].plaquinha ? 22 : 0),
            ),
            child: _Quadro(
              obra: acervo[_obraDaVaga[i]],
              alturaImagem: _vagas[i].rect.height,
              plaquinha: _vagas[i].plaquinha,
              // Obras mais apagadas no celular, onde ficam atrás do conteúdo.
              opacidade: _largo ? widget.intensidade : 0.4,
              cacheWidth: (_vagas[i].rect.width * dpr).round(),
            ),
          ),
        // Holofote, vinheta e linhas de varredura: pintados uma só vez.
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _HolofotePainter(largo: _largo)),
          ),
        ),
      ],
    );
  }
}

/// Um quadro: moldura dourada dupla, a obra e a plaquinha com o título.
class _Quadro extends StatefulWidget {
  const _Quadro({
    required this.obra,
    required this.alturaImagem,
    required this.plaquinha,
    required this.opacidade,
    required this.cacheWidth,
  });

  final Obra obra;
  final double alturaImagem;
  final bool plaquinha;
  final double opacidade;
  final int cacheWidth;

  @override
  State<_Quadro> createState() => _QuadroState();
}

class _QuadroState extends State<_Quadro> with SingleTickerProviderStateMixin {
  /// Faixa de luz que atravessa o quadro quando uma obra nova aparece.
  late final _brilho = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didUpdateWidget(covariant _Quadro old) {
    super.didUpdateWidget(old);
    if (old.obra != widget.obra) _brilho.forward(from: 0);
  }

  @override
  void dispose() {
    _brilho.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final obra = widget.obra;
    final imagem = Image.asset(
      obra.asset,
      key: ValueKey(obra.arquivo),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: widget.cacheWidth,
      opacity: AlwaysStoppedAnimation(widget.opacidade),
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: widget.alturaImagem,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: DecoColors.ouro.withValues(alpha: 0.55),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: DecoColors.ouro.withValues(alpha: 0.3),
                      width: 0.6,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 1400),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: ScaleTransition(
                                scale: Tween(
                                  begin: 1.06,
                                  end: 1.0,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: imagem,
                          ),
                          AnimatedBuilder(
                            animation: _brilho,
                            builder: (_, _) => _brilho.isAnimating
                                ? CustomPaint(
                                    painter: _BrilhoPainter(_brilho.value),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.plaquinha)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 900),
                child: Text(
                  obra.titulo.toUpperCase(),
                  key: ValueKey(obra.arquivo),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.noScaling,
                  style: DecoFonts.labelStyle(
                    size: 9,
                    spacing: 2.4,
                    weight: 500,
                    color: DecoColors.ouro.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Faixa diagonal de luz dourada/turquesa: o "holograma" ligando.
class _BrilhoPainter extends CustomPainter {
  _BrilhoPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final x = -0.6 + t * 2.2; // atravessa da esquerda para a direita
    final fade = math.sin(t * math.pi); // acende e apaga suavemente
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = LinearGradient(
          begin: Alignment(-1 + x * 2, -1),
          end: Alignment(-1 + (x + 0.5) * 2, 1),
          colors: [
            Colors.transparent,
            const Color(0xFF7FE3D8).withValues(alpha: 0.16 * fade),
            DecoColors.ouroClaro.withValues(alpha: 0.32 * fade),
            Colors.transparent,
          ],
          stops: const [0, 0.42, 0.55, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _BrilhoPainter old) => old.t != t;
}

/// Escurece o centro (onde ficam os botões) e as bordas, e passa linhas de
/// varredura bem sutis por cima de tudo, como uma projeção holográfica.
class _HolofotePainter extends CustomPainter {
  _HolofotePainter({required this.largo});
  final bool largo;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    if (largo) {
      // Corredor: escuro no meio, obras mais vivas nas alas.
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              DecoColors.mataEscura.withValues(alpha: 0.55),
              DecoColors.mataEscura.withValues(alpha: 0),
              DecoColors.mataEscura.withValues(alpha: 0.85),
              DecoColors.mataEscura,
              DecoColors.mataEscura.withValues(alpha: 0.85),
              DecoColors.mataEscura.withValues(alpha: 0),
              DecoColors.mataEscura.withValues(alpha: 0.55),
            ],
            stops: const [0, 0.14, 0.3, 0.5, 0.7, 0.86, 1],
          ).createShader(rect),
      );
    } else {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: 0.9,
            colors: [
              DecoColors.mataEscura.withValues(alpha: 0.82),
              DecoColors.mataEscura.withValues(alpha: 0.35),
            ],
          ).createShader(rect),
      );
    }

    // Vinheta de cima para baixo, para o cabeçalho ter contraste.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            DecoColors.mataEscura.withValues(alpha: 0.7),
            DecoColors.mataEscura.withValues(alpha: 0),
            DecoColors.mataEscura.withValues(alpha: 0),
            DecoColors.mataEscura.withValues(alpha: 0.6),
          ],
          stops: const [0, 0.18, 0.8, 1],
        ).createShader(rect),
    );

    // Linhas de varredura do holograma.
    final scan = Paint()
      ..color = const Color(0xFF7FE3D8).withValues(alpha: 0.035)
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scan);
    }
  }

  @override
  bool shouldRepaint(covariant _HolofotePainter old) => old.largo != largo;
}

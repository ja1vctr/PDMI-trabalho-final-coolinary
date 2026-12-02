import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Cores do fundo: base creme/pêssego e "manchas" de luz amarela e laranja.
/// Troque aqui para mudar o clima do gradiente.
abstract final class GradientPalette {
  static const baseTop = Color(0xFFFFF4DC);
  static const baseBottom = Color(0xFFFFE0B8);
  static const blobs = [
    Color(0xFFFFC93C), // amarelo
    Color(0xFFF57C00), // laranja da marca
    Color(0xFFFFA26B), // pêssego
    Color(0xFFFFB300), // âmbar
  ];
}

/// Fundo em gradiente amarelo-laranja com manchas de luz flutuando devagar.
///
/// - Decorativo: fora do leitor de tela e sem capturar toques.
/// - "Reduzir movimento" ativo no sistema → fundo parado.
/// - Pausa quando a aba/app fica oculta.
/// - Atualiza a 30 quadros por segundo (o movimento é lento; mais que isso
///   só gastaria bateria).
class FloatingGradientBackground extends StatefulWidget {
  const FloatingGradientBackground({super.key});

  @override
  State<FloatingGradientBackground> createState() =>
      _FloatingGradientBackgroundState();
}

class _FloatingGradientBackgroundState extends State<FloatingGradientBackground>
    with SingleTickerProviderStateMixin {
  static const _frameInterval = 1 / 30;

  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final seconds = elapsed.inMicroseconds / 1e6;
      if (seconds - _time.value >= _frameInterval) _time.value = seconds;
    });
    _lifecycle = AppLifecycleListener(
      onHide: () => _ticker.muted = true,
      onShow: () => _ticker.muted = false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_ticker.isActive) _ticker.stop();
      _time.value = 0;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _lifecycle.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _GradientPainter(_time),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _GradientPainter extends CustomPainter {
  final ValueListenable<double> time;

  _GradientPainter(this.time) : super(repaint: time);

  /// Cada mancha percorre uma curva lenta (Lissajous) com ritmos diferentes,
  /// para o movimento nunca parecer repetido.
  static const _orbits = [
    // (centroX, centroY, amplitudeX, amplitudeY, períodoX, períodoY, raio)
    (0.20, 0.25, 0.18, 0.12, 23.0, 31.0, 0.55),
    (0.85, 0.30, 0.12, 0.20, 29.0, 19.0, 0.50),
    (0.70, 0.85, 0.20, 0.10, 37.0, 27.0, 0.60),
    (0.15, 0.80, 0.14, 0.16, 33.0, 41.0, 0.45),
  ];

  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _paint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [GradientPalette.baseTop, GradientPalette.baseBottom],
    ).createShader(rect);
    canvas.drawRect(rect, _paint);

    final t = time.value;
    final longest = math.max(size.width, size.height);
    for (var i = 0; i < _orbits.length; i++) {
      final (cx, cy, ax, ay, px, py, r) = _orbits[i];
      final center = Offset(
        (cx + ax * math.sin(2 * math.pi * t / px)) * size.width,
        (cy + ay * math.cos(2 * math.pi * t / py)) * size.height,
      );
      final radius = r * longest;
      final color = GradientPalette.blobs[i];
      _paint.shader = RadialGradient(
        colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GradientPainter old) => old.time != time;
}

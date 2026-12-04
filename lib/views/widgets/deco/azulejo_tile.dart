import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/deco_brasil.dart';

/// Objetos da cozinha brasileira pintados no centro do azulejo.
enum AzulejoMotivo {
  cafezinho('Cafezinho', 'uma xícara de cafezinho'),
  filtroDeBarro('Filtro de barro', 'um filtro de barro'),
  abacaxi('Abacaxi', 'um abacaxi');

  const AzulejoMotivo(this.nome, this.descricao);
  final String nome;
  final String descricao;
}

/// Azulejo português (ramagens azuis sobre fundo areia) com um objeto
/// brasileiro no centro. Cresce de leve ao passar o mouse e mostra o nome.
class AzulejoTile extends StatefulWidget {
  const AzulejoTile({super.key, required this.motivo, this.size = 104});

  final AzulejoMotivo motivo;
  final double size;

  @override
  State<AzulejoTile> createState() => _AzulejoTileState();
}

class _AzulejoTileState extends State<AzulejoTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 200);
    return Semantics(
      image: true,
      label: 'Azulejo com ${widget.motivo.descricao}',
      child: ExcludeSemantics(
        child: Tooltip(
          message: widget.motivo.nome,
          child: MouseRegion(
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: AnimatedScale(
              scale: _hover ? 1.06 : 1,
              duration: duration,
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: duration,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(color: DecoColors.ouro),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: _hover ? 0.45 : 0.3,
                      ),
                      blurRadius: _hover ? 16 : 6,
                      offset: Offset(0, _hover ? 8 : 3),
                    ),
                  ],
                ),
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _AzulejoPainter(widget.motivo),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Azulejo pequeno com um ícone num medalhão central. Decorativo: quem
/// usa o badge deve rotular a ação no próprio texto.
class AzulejoBadge extends StatelessWidget {
  const AzulejoBadge({super.key, required this.icon, this.size = 64});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(border: Border.all(color: DecoColors.ouro)),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _AzulejoPainter(null)),
              ),
            ),
            Container(
              width: size * 0.44,
              height: size * 0.44,
              decoration: BoxDecoration(
                color: DecoColors.papel,
                shape: BoxShape.circle,
                border: Border.all(color: DecoColors.azulCobalto, width: 1.5),
              ),
              child: Icon(icon, size: size * 0.26, color: DecoColors.terracota),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AzulejoPainter extends CustomPainter {
  _AzulejoPainter(this.motivo);

  /// Sem motivo, o centro fica livre (usado pelo [AzulejoBadge]).
  final AzulejoMotivo? motivo;

  late double _s;
  Offset _p(double x, double y) => Offset(x * _s, y * _s);

  @override
  void paint(Canvas canvas, Size size) {
    _s = size.shortestSide;
    final rect = Offset.zero & Size.square(_s);
    canvas.drawRect(rect, Paint()..color = DecoColors.azulejoFundo);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
        ).createShader(rect),
    );

    // As ramagens se repetem girando 90° em cada lado.
    for (var k = 0; k < 4; k++) {
      canvas.save();
      canvas.translate(_s / 2, _s / 2);
      canvas.rotate(k * math.pi / 2);
      canvas.translate(-_s / 2, -_s / 2);
      _corner(canvas);
      _edgeScrolls(canvas);
      canvas.restore();
    }

    switch (motivo) {
      case AzulejoMotivo.cafezinho:
        _cafezinho(canvas);
      case AzulejoMotivo.filtroDeBarro:
        _filtro(canvas);
      case AzulejoMotivo.abacaxi:
        _abacaxi(canvas);
      case null:
        break;
    }
  }

  /// Folha alongada apontando para +x, a partir da origem.
  Path _leaf(double len, double w) => Path()
    ..moveTo(0, 0)
    ..cubicTo(len * 0.3, -w, len * 0.75, -w * 0.8, len, 0)
    ..cubicTo(len * 0.75, w * 0.8, len * 0.3, w, 0, 0);

  /// Leque de folhas de acanto no canto superior esquerdo.
  void _corner(Canvas canvas) {
    final dark = Paint()..color = DecoColors.azulCobalto;
    final light = Paint()..color = DecoColors.azulClaro;
    const petals = [
      (0.28, 0.24),
      (math.pi / 4, 0.30),
      (math.pi / 2 - 0.28, 0.24),
    ];
    for (final (angle, len) in petals) {
      canvas.save();
      canvas.translate(_s * 0.03, _s * 0.03);
      canvas.rotate(angle);
      canvas.drawPath(_leaf(len * _s, 0.075 * _s), dark);
      canvas.translate(len * _s * 0.18, 0);
      canvas.drawPath(_leaf(len * _s * 0.6, 0.03 * _s), light);
      canvas.restore();
    }
    canvas.drawCircle(_p(0.235, 0.235), 0.022 * _s, dark);
  }

  /// Par de volutas espelhadas no meio da borda de cima, com uma gota.
  void _edgeScrolls(Canvas canvas) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.026 * _s
      ..strokeCap = StrokeCap.round
      ..color = DecoColors.azulCobalto;
    final dot = Paint()..color = DecoColors.azulCobalto;
    for (final mirror in [false, true]) {
      double x(double v) => mirror ? _s - v * _s : v * _s;
      const cx = 0.40, cy = 0.10;
      final path = Path()..moveTo(x(0.5), 0.035 * _s);
      Offset end = Offset.zero;
      for (var i = 0; i <= 24; i++) {
        final t = i / 24;
        final a = -math.pi / 2 - t * 1.7 * math.pi;
        final r = 0.065 * (1 - 0.65 * t);
        end = Offset(x(cx + r * math.cos(a)), (cy + r * math.sin(a)) * _s);
        path.lineTo(end.dx, end.dy);
      }
      canvas.drawPath(path, stroke);
      canvas.drawCircle(end, 0.018 * _s, dot);
    }
    canvas.save();
    canvas.translate(_s / 2, 0.02 * _s);
    canvas.rotate(math.pi / 2);
    canvas.drawPath(_leaf(0.13 * _s, 0.04 * _s), dot);
    canvas.restore();
  }

  void _cafezinho(Canvas canvas) {
    final steam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.018 * _s
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.85);
    for (final x in [0.45, 0.54]) {
      canvas.drawPath(
        Path()
          ..moveTo(x * _s, 0.39 * _s)
          ..cubicTo(
            (x - 0.04) * _s,
            0.35 * _s,
            (x + 0.04) * _s,
            0.31 * _s,
            x * _s,
            0.26 * _s,
          ),
        steam,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: _p(0.5, 0.70),
        width: 0.54 * _s,
        height: 0.12 * _s,
      ),
      Paint()..color = DecoColors.caramelo,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: _p(0.5, 0.69),
        width: 0.30 * _s,
        height: 0.05 * _s,
      ),
      Paint()..color = const Color(0xFFA86F2C),
    );
    // Alça.
    canvas.drawArc(
      Rect.fromCircle(center: _p(0.63, 0.51), radius: 0.055 * _s),
      -math.pi / 2,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.024 * _s
        ..color = DecoColors.terracota,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.35 * _s, 0.43 * _s)
        ..lineTo(0.63 * _s, 0.43 * _s)
        ..quadraticBezierTo(0.62 * _s, 0.62 * _s, 0.575 * _s, 0.675 * _s)
        ..lineTo(0.425 * _s, 0.675 * _s)
        ..quadraticBezierTo(0.38 * _s, 0.62 * _s, 0.35 * _s, 0.43 * _s),
      Paint()..color = DecoColors.terracota,
    );
    canvas.drawLine(
      _p(0.39, 0.48),
      _p(0.41, 0.62),
      Paint()
        ..strokeWidth = 0.02 * _s
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.25),
    );
    final top = Rect.fromCenter(
      center: _p(0.49, 0.432),
      width: 0.28 * _s,
      height: 0.055 * _s,
    );
    canvas.drawOval(top, Paint()..color = DecoColors.cacau);
    canvas.drawOval(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.01 * _s
        ..color = DecoColors.caramelo,
    );
  }

  void _filtro(Canvas canvas) {
    const dark = Color(0xFF9C4A20);
    const band = Color(0xFFA8321E);
    RRect box(double l, double t, double r, double b, [double rad = 0.02]) =>
        RRect.fromLTRBR(
          l * _s,
          t * _s,
          r * _s,
          b * _s,
          Radius.circular(rad * _s),
        );
    final barro = Paint()..color = DecoColors.barro;

    canvas.drawRRect(
      box(0.47, 0.235, 0.53, 0.28, 0.015),
      Paint()..color = dark,
    );
    canvas.drawRRect(box(0.39, 0.27, 0.61, 0.31, 0.012), Paint()..color = dark);
    canvas.drawRRect(box(0.38, 0.31, 0.62, 0.50, 0.03), barro);
    canvas.drawRRect(box(0.37, 0.50, 0.63, 0.66, 0.035), barro);
    canvas.drawRect(
      Rect.fromLTRB(0.44 * _s, 0.66 * _s, 0.56 * _s, 0.70 * _s),
      Paint()..color = dark,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.44 * _s, 0.70 * _s)
        ..lineTo(0.56 * _s, 0.70 * _s)
        ..lineTo(0.61 * _s, 0.765 * _s)
        ..lineTo(0.39 * _s, 0.765 * _s)
        ..close(),
      barro,
    );
    for (final y in [0.31, 0.495, 0.655]) {
      canvas.drawRect(
        Rect.fromLTRB(
          0.375 * _s,
          (y - 0.009) * _s,
          0.625 * _s,
          (y + 0.009) * _s,
        ),
        Paint()..color = band,
      );
    }
    canvas.drawRRect(
      box(0.41, 0.33, 0.44, 0.64, 0.015),
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );
    // Torneirinha.
    final tap = Paint()..color = const Color(0xFF6B4A2B);
    canvas.drawRect(
      Rect.fromLTRB(0.55 * _s, 0.575 * _s, 0.60 * _s, 0.595 * _s),
      tap,
    );
    canvas.drawRect(
      Rect.fromLTRB(0.582 * _s, 0.595 * _s, 0.60 * _s, 0.625 * _s),
      tap,
    );
  }

  void _abacaxi(Canvas canvas) {
    const leafDark = Color(0xFF465026);
    final crown = [
      (-math.pi / 2, 0.17, DecoColors.oliva),
      (-math.pi / 2 - 0.38, 0.15, leafDark),
      (-math.pi / 2 + 0.38, 0.15, leafDark),
      (-math.pi / 2 - 0.78, 0.12, DecoColors.oliva),
      (-math.pi / 2 + 0.78, 0.12, DecoColors.oliva),
    ];
    for (final (angle, len, color) in crown.reversed) {
      canvas.save();
      canvas.translate(0.5 * _s, 0.41 * _s);
      canvas.rotate(angle);
      canvas.drawPath(_leaf(len * _s, 0.035 * _s), Paint()..color = color);
      canvas.restore();
    }
    final body = Rect.fromCenter(
      center: _p(0.5, 0.57),
      width: 0.29 * _s,
      height: 0.35 * _s,
    );
    canvas.drawOval(body, Paint()..color = const Color(0xFFD9A441));
    canvas.save();
    canvas.clipPath(Path()..addOval(body));
    final hatch = Paint()
      ..strokeWidth = 0.012 * _s
      ..color = const Color(0xFFA8731F);
    for (var d = -0.4; d <= 0.4; d += 0.06) {
      canvas.drawLine(_p(0.5 + d - 0.2, 0.37), _p(0.5 + d + 0.2, 0.77), hatch);
      canvas.drawLine(_p(0.5 + d + 0.2, 0.37), _p(0.5 + d - 0.2, 0.77), hatch);
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: _p(0.44, 0.52),
        width: 0.06 * _s,
        height: 0.16 * _s,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzulejoPainter old) => old.motivo != motivo;
}

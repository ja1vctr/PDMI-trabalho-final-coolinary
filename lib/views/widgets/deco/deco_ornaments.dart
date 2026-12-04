import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../theme/deco_brasil.dart';

/// Moldura Art Déco: duas linhas paralelas com cantos em "degrau" e
/// losangos no meio das bordas de cima e de baixo.
class DecoFrame extends StatelessWidget {
  const DecoFrame({
    super.key,
    required this.child,
    this.color = DecoColors.ouro,
    this.padding = const EdgeInsets.all(28),
    this.notch = 14,
    this.fill,
    this.shadowColor,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final double notch;

  /// Preenchimento opcional da área interna (destaca o conteúdo do fundo).
  final Color? fill;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DecoFramePainter(
      color: color,
      notch: notch,
      fill: fill,
      shadowColor: shadowColor,
    ),
    child: Padding(padding: padding, child: child),
  );
}

class _DecoFramePainter extends CustomPainter {
  _DecoFramePainter({
    required this.color,
    required this.notch,
    this.fill,
    this.shadowColor,
  });

  final Color color;
  final double notch;
  final Color? fill;
  final Color? shadowColor;

  static Path _notched(Rect r, double n) => Path()
    ..moveTo(r.left + n, r.top)
    ..lineTo(r.right - n, r.top)
    ..lineTo(r.right - n, r.top + n)
    ..lineTo(r.right, r.top + n)
    ..lineTo(r.right, r.bottom - n)
    ..lineTo(r.right - n, r.bottom - n)
    ..lineTo(r.right - n, r.bottom)
    ..lineTo(r.left + n, r.bottom)
    ..lineTo(r.left + n, r.bottom - n)
    ..lineTo(r.left, r.bottom - n)
    ..lineTo(r.left, r.top + n)
    ..lineTo(r.left + n, r.top + n)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final outer = (Offset.zero & size).deflate(1);
    final outerPath = _notched(outer, notch);
    if (shadowColor != null) {
      canvas.drawShadow(outerPath, shadowColor!, 8, false);
    }
    if (fill != null) canvas.drawPath(outerPath, Paint()..color = fill!);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = 1.4;
    canvas.drawPath(outerPath, line);
    canvas.drawPath(_notched(outer.deflate(6), notch), line..strokeWidth = 0.8);

    // Losangos no meio das bordas, "quebrando" a linha como nos letreiros.
    final solid = Paint()..color = color;
    for (final y in [outer.top, outer.bottom]) {
      final c = Offset(outer.center.dx, y);
      if (fill != null) {
        canvas.drawCircle(c, 9, Paint()..color = fill!);
      }
      canvas.drawPath(_diamond(c, 6), solid);
    }
    // Pontinhos nos degraus.
    for (final c in [
      outer.topLeft + Offset(notch, notch),
      outer.topRight + Offset(-notch, notch),
      outer.bottomLeft + Offset(notch, -notch),
      outer.bottomRight + Offset(-notch, -notch),
    ]) {
      canvas.drawCircle(c, 2, solid);
    }
  }

  @override
  bool shouldRepaint(covariant _DecoFramePainter old) =>
      old.color != color || old.notch != notch || old.fill != fill;
}

Path _diamond(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r)
  ..lineTo(c.dx + r, c.dy)
  ..lineTo(c.dx, c.dy + r)
  ..lineTo(c.dx - r, c.dy)
  ..close();

/// Linha — losango — texto — losango — linha.
///
/// Sem [lineLength], as linhas ocupam toda a largura. Com [lineLength], as
/// linhas têm tamanho fixo e o texto pode quebrar em telas estreitas.
class DiamondDivider extends StatelessWidget {
  const DiamondDivider({
    super.key,
    this.label,
    this.color = DecoColors.ouro,
    this.style,
    this.lineLength,
  });

  final String? label;
  final Color color;
  final TextStyle? style;
  final double? lineLength;

  @override
  Widget build(BuildContext context) {
    Widget diamond() => ExcludeSemantics(
      child: CustomPaint(
        size: const Size(10, 10),
        painter: _DiamondPainter(color),
      ),
    );
    final fixed = lineLength != null;
    Widget line() {
      final bar = Container(width: lineLength, height: 1, color: color);
      return fixed ? bar : Expanded(child: bar);
    }

    final text = label == null
        ? null
        : Text(
            label!,
            textAlign: TextAlign.center,
            style: style ?? DecoFonts.labelStyle(color: color),
          );
    return Row(
      mainAxisSize: fixed ? MainAxisSize.min : MainAxisSize.max,
      children: [
        line(),
        const SizedBox(width: 8),
        diamond(),
        if (text != null) ...[
          const SizedBox(width: 10),
          fixed ? Flexible(child: text) : text,
          const SizedBox(width: 10),
          diamond(),
        ],
        const SizedBox(width: 8),
        line(),
      ],
    );
  }
}

class _DiamondPainter extends CustomPainter {
  _DiamondPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    _diamond(size.center(Offset.zero), size.shortestSide / 2),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(covariant _DiamondPainter old) => old.color != color;
}

/// Logotipo tipográfico "Casa Cuia" inspirado nos letreiros Art Déco: um
/// "C" gigante que abraça o resto do nome.
class DecoLogotype extends StatelessWidget {
  const DecoLogotype({super.key, this.size = 56, this.color = DecoColors.ouro});

  /// Altura de referência das letras menores.
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final overlap = size * 0.30;
    final style = TextStyle(
      fontFamily: DecoFonts.display,
      color: color,
      height: 1,
      // O logotipo é decorativo e já vem dentro de um FittedBox: não deve
      // crescer duas vezes com a fonte do sistema.
    );
    return Semantics(
      header: true,
      label: 'Casa Cuia',
      child: ExcludeSemantics(
        child: MediaQuery.withNoTextScaling(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.translate(
                offset: Offset(overlap / 2, 0),
                child: Text('C', style: style.copyWith(fontSize: size * 2)),
              ),
              Transform.translate(
                offset: Offset(-overlap / 2, size * 0.04),
                child: Text(
                  'ASA CUIA',
                  style: style.copyWith(
                    fontSize: size,
                    letterSpacing: size * 0.06,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Arco de raios de sol (leque Art Déco) com o chapéu de chef da marca
/// desenhado em linhas douradas.
class DecoEmblem extends StatelessWidget {
  const DecoEmblem({super.key, this.width = 260});
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * 0.52),
      painter: _EmblemPainter(),
    ),
  );
}

class _EmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 1);
    final r = math.min(size.width / 2, size.height) - 2;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = DecoColors.ouro
      ..strokeCap = StrokeCap.round;

    void arc(double radius, double w) => canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      line..strokeWidth = w,
    );

    arc(r, 1.4);
    arc(r * 0.93, 0.8);
    arc(r * 0.50, 1.2);

    // Raios alternando longo/curto.
    const rays = 19;
    for (var i = 1; i < rays; i++) {
      final a = math.pi + i * math.pi / rays;
      final end = i.isEven ? r * 0.86 : r * 0.74;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * (r * 0.56),
        center + dir * end,
        line..strokeWidth = i.isEven ? 1.2 : 0.8,
      );
    }
    canvas.drawLine(
      center - Offset(r, 0),
      center + Offset(r, 0),
      line..strokeWidth = 1.4,
    );

    // Chapéu de chef (o mesmo da logo, em versão de linha).
    final w = r * 0.54;
    final h = r * 0.40;
    final o = Offset(center.dx - w / 2, center.dy - h - r * 0.04);
    Path circle(double x, double y, double rad) => Path()
      ..addOval(
        Rect.fromCircle(center: o + Offset(x * w, y * h), radius: rad * w),
      );
    var hat = Path.combine(
      PathOperation.union,
      circle(0.27, 0.45, 0.23),
      circle(0.73, 0.45, 0.23),
    );
    hat = Path.combine(PathOperation.union, hat, circle(0.5, 0.30, 0.28));
    hat = Path.combine(
      PathOperation.union,
      hat,
      Path()..addRect(
        Rect.fromLTRB(
          o.dx + w * 0.2,
          o.dy + h * 0.55,
          o.dx + w * 0.8,
          o.dy + h,
        ),
      ),
    );
    canvas.drawPath(
      hat,
      line
        ..color = DecoColors.ouroClaro
        ..strokeWidth = 1.6,
    );
    canvas.drawLine(
      o + Offset(w * 0.2, h * 0.78),
      o + Offset(w * 0.8, h * 0.78),
      line..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Lado do pôster que termina em ondas (calçadão de Copacabana).
enum WaveSide { right, bottom }

/// Fundo verde do pôster: vinheta, folhagens tropicais recortadas (à la
/// Burle Marx/Matisse) e a borda em ondas com linhas douradas.
class DecoPosterBackground extends StatelessWidget {
  const DecoPosterBackground({super.key, required this.side});
  final WaveSide side;

  static const amplitude = 9.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _PosterPainter(side),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _PosterPainter extends CustomPainter {
  _PosterPainter(this.side);
  final WaveSide side;

  static const _a = DecoPosterBackground.amplitude;
  static const _wavelength = 120.0;

  /// Contorno da onda deslocado [inset] para dentro do verde.
  List<Offset> _wave(Size s, double inset) {
    final pts = <Offset>[];
    if (side == WaveSide.right) {
      for (var y = 0.0; y <= s.height + 4; y += 4) {
        final x = s.width - _a + _a * math.sin(2 * math.pi * y / _wavelength);
        pts.add(Offset(x - _a - inset, y));
      }
    } else {
      for (var x = 0.0; x <= s.width + 4; x += 4) {
        final y = s.height - _a + _a * math.sin(2 * math.pi * x / _wavelength);
        pts.add(Offset(x, y - _a - inset));
      }
    }
    return pts;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final edge = _wave(size, 0);
    final shape = Path();
    if (side == WaveSide.right) {
      shape.addPolygon([
        const Offset(0, 0),
        ...edge,
        Offset(0, size.height),
      ], true);
    } else {
      shape.addPolygon([
        const Offset(0, 0),
        ...edge,
        Offset(size.width, 0),
      ], true);
    }

    canvas.drawPath(shape, Paint()..color = DecoColors.mata);
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 1.1,
          colors: [
            DecoColors.mata.withValues(alpha: 0),
            DecoColors.mataEscura.withValues(alpha: 0.85),
          ],
        ).createShader(rect),
    );

    final ref = size.shortestSide;
    _fan(
      canvas,
      base: Offset(-ref * 0.04, size.height + ref * 0.04),
      length: ref * 0.62,
      rotation: 0.35,
      color: DecoColors.oliva.withValues(alpha: 0.55),
    );
    _fan(
      canvas,
      base: Offset(size.width + ref * 0.02, -ref * 0.05),
      length: ref * 0.48,
      rotation: math.pi + 0.45,
      color: DecoColors.terracota.withValues(alpha: 0.4),
    );
    canvas.restore();

    // Ondas do calçadão, em ouro, acompanhando a borda.
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = DecoColors.ouro;
    canvas.drawPath(
      Path()..addPolygon(_wave(size, 8), false),
      gold..strokeWidth = 1.6,
    );
    canvas.drawPath(
      Path()..addPolygon(_wave(size, 15), false),
      gold
        ..strokeWidth = 0.8
        ..color = DecoColors.ouro.withValues(alpha: 0.6),
    );
  }

  /// Leque de folhas compridas saindo de um ponto (como a folhagem da
  /// paleta de referência).
  void _fan(
    Canvas canvas, {
    required Offset base,
    required double length,
    required double rotation,
    required Color color,
  }) {
    const angles = [-1.25, -0.8, -0.35, 0.1, 0.55];
    const scales = [0.7, 0.92, 1.0, 0.85, 0.62];
    final leafPaint = Paint()..color = color;
    final vein = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = DecoColors.mataEscura.withValues(alpha: 0.5);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(rotation);
    for (var i = 0; i < angles.length; i++) {
      final l = length * scales[i];
      final w = l * 0.2;
      canvas.save();
      canvas.rotate(angles[i]);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(w, -l * 0.25, w * 0.9, -l * 0.8, 0, -l)
          ..cubicTo(-w * 0.9, -l * 0.8, -w, -l * 0.25, 0, 0),
        leafPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, -l * 0.12)
          ..quadraticBezierTo(w * 0.15, -l * 0.5, 0, -l * 0.88),
        vein,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PosterPainter old) => old.side != side;
}

/// Papel creme com uma treliça de losangos quase invisível.
class DecoPaperBackground extends StatelessWidget {
  const DecoPaperBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _PaperPainter(), child: child);
}

class _PaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = DecoColors.papel);
    final line = Paint()
      ..color = DecoColors.ouroVelho.withValues(alpha: 0.09)
      ..strokeWidth = 1;
    const step = 56.0;
    final span = size.width + size.height;
    for (var d = -size.height; d < span; d += step) {
      canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), line);
      canvas.drawLine(Offset(d + size.height, 0), Offset(d, size.height), line);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Borda Art Déco para o tema global (cartões, diálogos, menus): cantos
/// retos em "degrau" com filete dourado duplo, igual à caixa do login.
///
/// Como é um [ShapeBorder], qualquer `Card`, `Dialog` ou `ExpansionTile`
/// do app ganha o formato só pelo tema, sem mudar a lógica das telas.
class DecoNotchBorder extends OutlinedBorder {
  const DecoNotchBorder({
    super.side = const BorderSide(color: DecoColors.ouroVelho, width: 1.2),
    this.notch = 9,
    this.innerLine = true,
  });

  final double notch;

  /// Desenha o segundo filete, mais fino, por dentro.
  final bool innerLine;

  static Path _path(Rect r, double n) {
    final k = math.min(n, r.shortestSide / 4);
    return Path()
      ..moveTo(r.left + k, r.top)
      ..lineTo(r.right - k, r.top)
      ..lineTo(r.right - k, r.top + k)
      ..lineTo(r.right, r.top + k)
      ..lineTo(r.right, r.bottom - k)
      ..lineTo(r.right - k, r.bottom - k)
      ..lineTo(r.right - k, r.bottom)
      ..lineTo(r.left + k, r.bottom)
      ..lineTo(r.left + k, r.bottom - k)
      ..lineTo(r.left, r.bottom - k)
      ..lineTo(r.left, r.top + k)
      ..lineTo(r.left + k, r.top + k)
      ..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width), notch);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, notch);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = side.color
      ..strokeWidth = side.width;
    canvas.drawPath(_path(rect.deflate(side.width / 2), notch), line);
    if (innerLine && rect.shortestSide > 40) {
      canvas.drawPath(
        _path(rect.deflate(5), notch),
        line
          ..strokeWidth = side.width * 0.6
          ..color = side.color.withValues(alpha: side.color.a * 0.7),
      );
    }
  }

  @override
  DecoNotchBorder copyWith({BorderSide? side, double? notch}) =>
      DecoNotchBorder(
        side: side ?? this.side,
        notch: notch ?? this.notch,
        innerLine: innerLine,
      );

  @override
  ShapeBorder scale(double t) =>
      copyWith(side: side.scale(t), notch: notch * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is DecoNotchBorder
      ? copyWith(
          side: BorderSide.lerp(a.side, side, t),
          notch: lerpDouble(a.notch, notch, t),
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is DecoNotchBorder
      ? copyWith(
          side: BorderSide.lerp(side, b.side, t),
          notch: lerpDouble(notch, b.notch, t),
        )
      : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is DecoNotchBorder &&
      other.side == side &&
      other.notch == notch &&
      other.innerLine == innerLine;

  @override
  int get hashCode => Object.hash(side, notch, innerLine);
}

/// Título de seção sobre o fundo escuro: losango — TEXTO — losango,
/// sempre centralizado (o [Center] evita que a linha encolhida encoste
/// à esquerda dentro de colunas esticadas).
class DecoSectionTitle extends StatelessWidget {
  const DecoSectionTitle(
    this.text, {
    super.key,
    this.color = DecoColors.ouroClaro,
    this.size = 12,
  });

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 480;
    return Semantics(
      header: true,
      child: Center(
        child: DiamondDivider(
          label: text.toUpperCase(),
          lineLength: compact ? 14 : 36,
          color: color,
          style: DecoFonts.labelStyle(
            size: size,
            spacing: compact ? 1.6 : 2.6,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Moldura de museu para fotos (filete dourado duplo + passe-partout).
class DecoPhotoFrame extends StatelessWidget {
  const DecoPhotoFrame({
    super.key,
    required this.child,
    this.color = DecoColors.ouroVelho,
    this.mat = DecoColors.papel,
  });

  final Widget child;
  final Color color;
  final Color mat;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: mat,
      border: Border.all(color: color, width: 1.2),
    ),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.6), width: 0.6),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ClipRect(child: child),
        ),
      ),
    ),
  );
}

/// Seta dentro de um losango dourado: indica que o item leva a outra tela.
/// Decorativa (o leitor de tela já lê o item inteiro como botão).
class DecoChevron extends StatelessWidget {
  const DecoChevron({
    super.key,
    this.color = DecoColors.ouroVelho,
    this.iconColor = DecoColors.terracota,
    this.fill = Colors.transparent,
    this.icon = Icons.arrow_forward,
  });

  final Color color;
  final Color iconColor;
  final Color fill;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                color: fill,
                border: Border.all(color: color, width: 1.2),
              ),
            ),
          ),
          Icon(icon, size: 16, color: iconColor),
        ],
      ),
    ),
  );
}

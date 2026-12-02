import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Barra de busca em forma de peitoril de janela com vasos de temperos.
///
/// Os vasos ficam *acima* do campo, nas pontas, então nunca cobrem o texto
/// digitado. O campo em si é o peitoril: claro, com borda inferior em
/// relevo (parece uma superfície onde se escreve) e contorno laranja quando
/// está em foco.
class WindowsillSearchBar extends StatefulWidget {
  /// Conteúdo do peitoril: normalmente um campo de texto ou um menu.
  final Widget child;

  const WindowsillSearchBar({super.key, required this.child});

  @override
  State<WindowsillSearchBar> createState() => _WindowsillSearchBarState();
}

class _WindowsillSearchBarState extends State<WindowsillSearchBar> {
  static const _gardenHeight = 54.0;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.field + 2);

    // Dentro do peitoril, o campo não desenha a própria caixa: o peitoril
    // já é a caixa.
    final fieldTheme = Theme.of(context).copyWith(
      inputDecorationTheme: const InputDecorationTheme(
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const ExcludeSemantics(
          child: SizedBox(
            height: _gardenHeight,
            child: CustomPaint(painter: _HerbGardenPainter()),
          ),
        ),
        // Borda de baixo mais escura = espessura do peitoril.
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: _focused ? AppColors.primary : AppColors.sillEdge,
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.sill,
              borderRadius: radius,
              border: Border.all(
                color: _focused ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
              child: Theme(data: fieldTheme, child: widget.child),
            ),
          ),
        ),
      ],
    );
  }
}

enum _Plant { columns, barrel, flowerCactus, basil, rosemary }

class _PotSpec {
  final double x;
  final Color color;
  final _Plant plant;
  final bool small;

  const _PotSpec(this.x, this.color, this.plant, {this.small = false});
}

/// Desenha os vasos com temperos e cactos sobre o peitoril.
class _HerbGardenPainter extends CustomPainter {
  const _HerbGardenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final ground = size.height + 1; // encosta no peitoril
    final roomy = w >= 420;

    final pots = [
      const _PotSpec(28, AppColors.potNavy, _Plant.columns),
      const _PotSpec(70, AppColors.potTerracotta, _Plant.barrel),
      if (roomy)
        const _PotSpec(
          108,
          AppColors.potBlack,
          _Plant.flowerCactus,
          small: true,
        ),
      _PotSpec(w - 74, AppColors.potPurple, _Plant.basil),
      _PotSpec(w - 30, AppColors.potRed, _Plant.rosemary, small: true),
    ];

    for (final pot in pots) {
      final potWidth = pot.small ? 24.0 : 30.0;
      final potHeight = pot.small ? 18.0 : 22.0;
      final soil = ground - potHeight + 4;

      // Sombra do vaso no peitoril.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(pot.x, ground - 1),
          width: potWidth * 0.95,
          height: 5,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.18),
      );

      switch (pot.plant) {
        case _Plant.columns:
          _drawColumnCactus(canvas, pot.x, soil);
        case _Plant.barrel:
          _drawBarrelCactus(canvas, pot.x, soil);
        case _Plant.flowerCactus:
          _drawFlowerCactus(canvas, pot.x, soil);
        case _Plant.basil:
          _drawBasil(canvas, pot.x, soil);
        case _Plant.rosemary:
          _drawRosemary(canvas, pot.x, soil);
      }
      _drawPot(canvas, pot.x, ground, potWidth, potHeight, pot.color);
    }
  }

  void _drawPot(
    Canvas canvas,
    double cx,
    double ground,
    double width,
    double height,
    Color color,
  ) {
    final top = ground - height;
    final body = Path()
      ..moveTo(cx - width / 2 + 2, top + 4)
      ..lineTo(cx + width / 2 - 2, top + 4)
      ..lineTo(cx + width * 0.36, ground - 1)
      ..quadraticBezierTo(cx, ground + 1, cx - width * 0.36, ground - 1)
      ..close();
    canvas.drawPath(body, Paint()..color = color);

    // Borda do vaso, um pouco mais clara.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - width / 2, top, width, 6),
        const Radius.circular(2),
      ),
      Paint()..color = Color.lerp(color, Colors.white, 0.18)!,
    );

    // Brilho de cerâmica esmaltada.
    canvas.drawLine(
      Offset(cx - width * 0.26, top + 9),
      Offset(cx - width * 0.22, ground - 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSpines(Canvas canvas, Rect area, {double step = 5}) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    var row = 0;
    for (var y = area.top + 3; y < area.bottom - 2; y += step) {
      final offset = row.isEven ? 0.0 : step / 2;
      for (var x = area.left + 2 + offset; x < area.right - 1; x += step) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
      row++;
    }
  }

  /// Cactos em colunas, como o vaso azul-marinho da foto.
  void _drawColumnCactus(Canvas canvas, double cx, double soil) {
    const columns = [(-7.5, 30.0), (0.0, 42.0), (7.5, 24.0)];
    for (final (dx, height) in columns) {
      final rect = Rect.fromLTWH(cx + dx - 3.6, soil - height, 7.2, height + 3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3.6)),
        Paint()..color = AppColors.cactus,
      );
      canvas.drawLine(
        Offset(rect.center.dx, rect.top + 3),
        Offset(rect.center.dx, rect.bottom),
        Paint()
          ..color = AppColors.herbDark.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
      _drawSpines(canvas, rect);
    }
  }

  /// Cacto redondo com um filhote, como o vaso de terracota.
  void _drawBarrelCactus(Canvas canvas, double cx, double soil) {
    final main = Rect.fromCenter(
      center: Offset(cx + 2, soil - 11),
      width: 22,
      height: 26,
    );
    final pup = Rect.fromCenter(
      center: Offset(cx - 9, soil - 5),
      width: 12,
      height: 12,
    );
    final fill = Paint()..color = AppColors.herbLight;
    canvas
      ..drawOval(pup, fill)
      ..drawOval(main, fill);

    // Gomos do cacto.
    final rib = Paint()
      ..color = AppColors.herbDark.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final dx in [-5.0, 0.0, 5.0]) {
      final path = Path()
        ..moveTo(main.center.dx + dx * 0.6, main.top + 2)
        ..quadraticBezierTo(
          main.center.dx + dx * 1.3,
          main.center.dy,
          main.center.dx + dx * 0.6,
          main.bottom - 1,
        );
      canvas.drawPath(path, rib);
    }
    _drawSpines(canvas, main.deflate(2), step: 4.5);
    _drawSpines(canvas, pup.deflate(1), step: 4);
  }

  /// Cacto fino com uma florzinha rosa no topo.
  void _drawFlowerCactus(Canvas canvas, double cx, double soil) {
    final body = Rect.fromLTWH(cx - 4.5, soil - 26, 9, 28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(4.5)),
      Paint()..color = AppColors.cactus,
    );
    _drawSpines(canvas, body, step: 4);
    final petal = Paint()..color = const Color(0xFFE85D8A);
    for (var i = 0; i < 5; i++) {
      final angle = i * 2 * math.pi / 5;
      canvas.drawCircle(
        Offset(cx + math.cos(angle) * 3, soil - 28 + math.sin(angle) * 3),
        2.4,
        petal,
      );
    }
    canvas.drawCircle(
      Offset(cx, soil - 28),
      1.8,
      Paint()..color = const Color(0xFFFFD54F),
    );
  }

  void _drawLeaf(
    Canvas canvas,
    Offset center,
    double angle,
    double length,
    Color color,
  ) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: length,
          height: length * 0.55,
        ),
        Paint()..color = color,
      )
      ..restore();
  }

  /// Manjericão: folhas largas e arredondadas.
  void _drawBasil(Canvas canvas, double cx, double soil) {
    final stem = Paint()
      ..color = AppColors.herbDark
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(cx, soil + 2), Offset(cx - 6, soil - 22), stem)
      ..drawLine(Offset(cx, soil + 2), Offset(cx + 1, soil - 30), stem)
      ..drawLine(Offset(cx, soil + 2), Offset(cx + 8, soil - 20), stem);

    const leaves = [
      (-11.0, -6.0, -0.5, 13.0, true),
      (11.0, -7.0, 0.5, 13.0, true),
      (-9.0, -18.0, -0.8, 12.0, false),
      (10.0, -19.0, 0.8, 12.0, false),
      (-3.0, -27.0, -1.2, 11.0, true),
      (5.0, -31.0, 1.1, 11.0, false),
      (1.0, -36.0, 1.57, 9.0, true),
    ];
    for (final (dx, dy, angle, size, light) in leaves) {
      _drawLeaf(
        canvas,
        Offset(cx + dx, soil + dy),
        angle,
        size,
        light ? AppColors.herbLight : AppColors.herbDark,
      );
    }
  }

  /// Alecrim: ramos finos com folhinhas em agulha.
  void _drawRosemary(Canvas canvas, double cx, double soil) {
    const tips = [(-9.0, -30.0), (0.0, -38.0), (8.0, -28.0)];
    final stem = Paint()
      ..color = AppColors.herbDark
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final needle = Paint()
      ..color = AppColors.herbDark
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final needleLight = Paint()
      ..color = AppColors.herbLight
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    for (final (dx, dy) in tips) {
      final start = Offset(cx + dx * 0.3, soil + 2);
      final end = Offset(cx + dx, soil + dy);
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(cx + dx * 0.4, soil + dy * 0.5, end.dx, end.dy),
        stem,
      );
      // Agulhas alternadas ao longo do ramo.
      for (var t = 0.2; t <= 1.0; t += 0.13) {
        final p = Offset.lerp(start, end, t)!;
        final side = ((t * 100).round() ~/ 13).isEven ? 1 : -1;
        canvas.drawLine(
          p,
          p + Offset(4.5 * side, -2.5),
          side > 0 ? needle : needleLight,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:material_ui/material_ui.dart';

/// SafeArea responsiva com suporte opcional a uma imagem de fundo.
class ResponsiveSafeArea extends StatelessWidget {
  static const double _largeScreenBreakpoint = 900;
  static const double _largeScreenMarginFactor = 0.30;

  final Widget child;
  final String? backgroundAsset;

  const ResponsiveSafeArea({
    super.key,
    required this.child,
    this.backgroundAsset,
  });

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth >= _largeScreenBreakpoint;
          final horizontalMargin = isLargeScreen
              ? constraints.maxWidth * _largeScreenMarginFactor
              : 0.0;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
            child: child,
          );
        },
      ),
    );

    final assetPath = backgroundAsset;
    if (assetPath == null) return content;

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
          colorFilter: const ColorFilter.mode(
            Colors.black54,
            BlendMode.srcOver,
          ),
        ),
      ),
      child: content,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../widgets/deco/deco_ornaments.dart';
import 'deco_brasil.dart';

/// Atalhos de cor usados pelas telas. Desde a identidade "Art Déco Brasil",
/// apontam para a paleta verde-mata + ouro + terracota de [DecoColors].
abstract final class AppColors {
  /// Destaques decorativos (ouro).
  static const brand = DecoColors.ouro;

  /// Ações principais: verde-mata com texto dourado/claro (contraste 8:1+).
  static const primary = DecoColors.mata;
  static const primaryContainer = DecoColors.creme;
  static const onPrimaryContainer = DecoColors.mata;

  /// Setas e ícones de ação sobre o papel creme (7,4:1).
  static const accent = DecoColors.terracota;
}

/// Cantos retos (90°), como nos ladrilhos.
abstract final class AppRadii {
  static const field = 0.0;
  static const card = 0.0;
}

ThemeData buildAppTheme() {
  const reto = RoundedRectangleBorder();
  const bordaCampo = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: Color(0xFFCDBB9A)),
  );

  final scheme =
      ColorScheme.fromSeed(
        seedColor: DecoColors.mata,
        brightness: Brightness.light,
      ).copyWith(
        primary: DecoColors.mata,
        onPrimary: DecoColors.ouroClaro,
        primaryContainer: DecoColors.creme,
        onPrimaryContainer: DecoColors.mata,
        secondary: DecoColors.terracota,
        onSecondary: DecoColors.papel,
        secondaryContainer: DecoColors.creme,
        onSecondaryContainer: DecoColors.cacau,
        tertiary: DecoColors.azulCobalto,
        surface: DecoColors.papel,
        onSurface: const Color(0xFF2A231D),
        onSurfaceVariant: DecoColors.tinta,
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: DecoColors.papel,
        surfaceContainer: DecoColors.papel,
        surfaceContainerHigh: const Color(0xFFF0E6D5),
        surfaceContainerHighest: DecoColors.creme,
        outline: DecoColors.ouroVelho,
        outlineVariant: const Color(0xFFCDBB9A),
        error: const Color(0xFFA3261B), // 6,3:1 sobre o papel
        surfaceTint: Colors.transparent,
      );

  final base = ThemeData(colorScheme: scheme);
  final labelText = DecoFonts.labelStyle(
    size: 14.5,
    weight: 700,
    spacing: 1.4,
    color: DecoColors.ouroClaro,
  );

  return base.copyWith(
    scaffoldBackgroundColor: DecoColors.mataEscura,
    textTheme: base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontFamily: DecoFonts.display,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontFamily: DecoFonts.display,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontFamily: DecoFonts.display,
        fontWeight: FontWeight.w600,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: DecoColors.ouroClaro,
      iconTheme: const IconThemeData(color: DecoColors.ouroClaro),
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(
        fontFamily: DecoFonts.display,
        fontSize: 28,
        color: DecoColors.ouroClaro,
        // Traço fantasma: a Poiret é fina demais sobre o fundo escuro.
        shadows: [Shadow(color: DecoColors.ouroClaro, blurRadius: 0.5)],
      ),
    ),
    // Campos: fundo branco, borda areia, foco verde bem visível (login).
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: bordaCampo,
      enabledBorder: bordaCampo,
      focusedBorder: bordaCampo.copyWith(
        borderSide: const BorderSide(color: DecoColors.mata, width: 2),
      ),
      errorBorder: bordaCampo.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: bordaCampo.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      prefixIconColor: DecoColors.terracota,
      suffixIconColor: DecoColors.tinta,
      floatingLabelStyle: const TextStyle(color: DecoColors.mata),
      helperStyle: const TextStyle(color: DecoColors.tinta),
    ),
    cardTheme: const CardThemeData(
      color: DecoColors.papel,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black,
      elevation: 4,
      shape: DecoNotchBorder(),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: DecoColors.papel,
      surfaceTintColor: Colors.transparent,
      shape: DecoNotchBorder(notch: 12),
      titleTextStyle: TextStyle(
        fontFamily: DecoFonts.display,
        fontSize: 26,
        color: DecoColors.mata,
        shadows: [Shadow(color: DecoColors.mata, blurRadius: 0.4)],
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DecoColors.mata,
        foregroundColor: DecoColors.ouroClaro,
        disabledBackgroundColor: const Color(0xFF55645B),
        disabledForegroundColor: DecoColors.creme,
        shape: reto,
        side: const BorderSide(color: DecoColors.ouro, width: 0.8),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: labelText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DecoColors.mata,
        backgroundColor: DecoColors.papel,
        side: const BorderSide(color: DecoColors.mata, width: 1.2),
        shape: reto,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: labelText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DecoColors.terracota,
        shape: reto,
        minimumSize: const Size(48, 48),
        textStyle: labelText.copyWith(letterSpacing: 0.8),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(shape: reto, minimumSize: const Size(44, 44)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: DecoColors.papel,
        foregroundColor: DecoColors.mata,
        selectedBackgroundColor: DecoColors.mata,
        selectedForegroundColor: DecoColors.ouroClaro,
        side: const BorderSide(color: DecoColors.ouro),
        shape: reto,
        minimumSize: const Size(48, 48),
        textStyle: labelText.copyWith(fontSize: 13.5, letterSpacing: 0.4),
      ),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(DecoColors.papel),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(DecoNotchBorder(notch: 6)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: DecoColors.papel,
      side: const BorderSide(color: DecoColors.ouroVelho),
      shape: reto,
      labelStyle: DecoFonts.labelStyle(
        size: 13,
        weight: 600,
        spacing: 0.6,
        color: DecoColors.mata,
      ),
      iconTheme: const IconThemeData(color: DecoColors.terracota, size: 18),
      deleteIconColor: DecoColors.tinta,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
      iconColor: DecoColors.terracota,
      collapsedIconColor: DecoColors.terracota,
      textColor: DecoColors.mata,
      collapsedTextColor: DecoColors.mata,
    ),
    listTileTheme: const ListTileThemeData(shape: reto),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: DecoColors.ouro,
      linearTrackColor: DecoColors.creme,
      circularTrackColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: DecoColors.mata,
      contentTextStyle: const TextStyle(color: DecoColors.papel, fontSize: 15),
      actionTextColor: DecoColors.ouroClaro,
      shape: const DecoNotchBorder(
        side: BorderSide(color: DecoColors.ouro),
        notch: 6,
        innerLine: false,
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: DecoColors.mataEscura,
        border: Border.all(color: DecoColors.ouro, width: 0.8),
      ),
      textStyle: const TextStyle(color: DecoColors.papel, fontSize: 13),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: DecoColors.mata,
      foregroundColor: DecoColors.ouroClaro,
      shape: DecoNotchBorder(
        side: BorderSide(color: DecoColors.ouro),
        notch: 6,
        innerLine: false,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? DecoColors.mata : null,
      ),
      checkColor: const WidgetStatePropertyAll(DecoColors.ouroClaro),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFCDBB9A)),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: DecoColors.mata,
      selectionColor: Color(0x55C9A24D),
      selectionHandleColor: DecoColors.mata,
    ),
  );
}

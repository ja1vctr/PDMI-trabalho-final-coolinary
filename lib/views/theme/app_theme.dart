import 'package:material_ui/material_ui.dart';

/// Identidade visual do Coolinary.
///
/// Paleta inspirada em uma janela de cozinha com vasos de temperos:
/// laranja (marca), terracota, roxo, azul-marinho e verde das ervas.
abstract final class AppColors {
  /// Laranja da marca. Usado em destaques grandes (ícones, fundos).
  static const brand = Color(0xFFF57C00);

  /// Laranja escurecido para botões com texto branco: contraste 4,8:1 (WCAG AA).
  static const primary = Color(0xFFB85600);
  static const primaryContainer = Color(0xFFFFE0C2);
  static const onPrimaryContainer = Color(0xFF3A1A00);

  // Vasos da "janela" das barras de busca.
  static const potNavy = Color(0xFF1F2A3A);
  static const potTerracotta = Color(0xFFC8642E);
  static const potPurple = Color(0xFF6B2C91);
  static const potBlack = Color(0xFF1A1A1A);
  static const potRed = Color(0xFFC62828);

  // Ervas.
  static const herbLight = Color(0xFF8DB360);
  static const herbDark = Color(0xFF4E7A3A);
  static const cactus = Color(0xFFA3B865);

  // Peitoril da janela.
  static const sill = Color(0xFFFBF8F3);
  static const sillEdge = Color(0xFFE3DACB);
}

abstract final class AppRadii {
  static const field = 16.0;
  static const card = 20.0;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.brand).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
  );

  final fieldShape = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.field),
    borderSide: BorderSide(color: scheme.outlineVariant),
  );

  const pill = StadiumBorder();

  return ThemeData(
    colorScheme: scheme,
    // Campos sempre parecem editáveis (affordance): fundo claro + borda
    // + foco laranja bem visível.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: fieldShape,
      enabledBorder: fieldShape,
      focusedBorder: fieldShape.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: fieldShape.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
    ),
    cardTheme: CardThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: pill,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: pill,
        minimumSize: const Size(48, 48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: scheme.onSurface,
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: Colors.white,
        side: BorderSide(color: scheme.outlineVariant),
        shape: pill,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    ),
    chipTheme: const ChipThemeData(shape: pill),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

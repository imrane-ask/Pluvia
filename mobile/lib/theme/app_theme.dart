
import 'package:material_ui/material_ui.dart';

class AppTheme {
  // PLUVIA visual identity
  static const Color background = Color(0xFF10382E);
  static const Color surface = Color(0xFF164438);
  static const Color primary = Color(0xFFC7E779);
  static const Color water = Color(0xFF559F89);
  static const Color textPrimary = Color(0xFFF5F7F3);
  static const Color textSecondary = Color(0xFFA6BCAD);
  static const Color border = Color(0xFF416454);

  // Risk severity colors
  static const Color normal = Color(0xFFC7E779);
  static const Color elevated = Color(0xFFEAB308);
  static const Color warning = Color(0xFFF5BB67);
  static const Color critical = Color(0xFFFB7777);
  static const Color offline = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,

      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: water,
        surface: surface,
        error: critical,
        onPrimary: background,
        onSurface: textPrimary,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: background,
        indicatorColor: surface,
      ),

      dividerColor: border,
    );
  }
}

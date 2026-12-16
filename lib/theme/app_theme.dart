import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color deepNight = Color(0xFF070B1E);
  static const Color midnightIndigo = Color(0xFF13183A);
  static const Color twilightViolet = Color(0xFF241B4B);
  static const Color accentCyan = Color(0xFF7CE8FF);
  static const Color accentLavender = Color(0xFFB794F6);
  static const Color softWhite = Color(0xFFF3F6FF);
  static const Color mutedText = Color(0xFFA7B1D6);
  static const Color exitCoral = Color(0xFFFF7B9C);

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: deepNight,
      colorScheme: const ColorScheme.dark(
        primary: accentCyan,
        secondary: accentLavender,
        surface: midnightIndigo,
        error: exitCoral,
        onPrimary: deepNight,
        onSecondary: deepNight,
        onSurface: softWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: softWhite,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: softWhite,
        displayColor: softWhite,
      ),
    );
  }
}

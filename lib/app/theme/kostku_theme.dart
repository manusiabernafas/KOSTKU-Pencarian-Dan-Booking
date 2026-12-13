import 'package:flutter/material.dart';

/// Palet warna resmi aplikasi Kostku.
abstract class KostkuColors {
  static const Color warmCream = Color(0xFFFAF4EC);
  static const Color ivoryCard = Color(0xFFFFFDF9);
  static const Color cardBorder = Color(0xFFE6DCD0);
  static const Color softCreamInput = Color(0xFFF3E6D3);
  static const Color espressoBrown = Color(0xFF2B1B12);
  static const Color caramelAccent = Color(0xFF8C4A08);
  static const Color secondaryText = Color(0xFF5C524B);
  static const Color dotInactive = Color(0xFFD2C4B4);
  static const Color errorBackground = Color(0xFFFDECE8);
  static const Color errorBorder = Color(0xFFF2C6BE);
  static const Color errorText = Color(0xFF9E2A1C);
}

/// Konfigurasi tema aplikasi Kostku (Light & Dark mode).
abstract class KostkuTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KostkuColors.warmCream,
      colorScheme: const ColorScheme.light(
        primary: KostkuColors.espressoBrown,
        onPrimary: Colors.white,
        secondary: KostkuColors.caramelAccent,
        onSecondary: Colors.white,
        surface: KostkuColors.ivoryCard,
        onSurface: KostkuColors.espressoBrown,
        error: KostkuColors.errorText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KostkuColors.warmCream,
        foregroundColor: KostkuColors.espressoBrown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KostkuColors.ivoryCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: KostkuColors.cardBorder),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KostkuColors.espressoBrown,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: KostkuColors.espressoBrown,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          color: KostkuColors.espressoBrown,
        ),
        bodySmall: TextStyle(
          color: KostkuColors.secondaryText,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: const ColorScheme.dark(
        primary: KostkuColors.softCreamInput,
        onPrimary: KostkuColors.espressoBrown,
        secondary: KostkuColors.caramelAccent,
      ),
    );
  }
}

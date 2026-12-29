import 'package:flutter/material.dart';

/// Palet warna resmi aplikasi Kostku (Light mode constants).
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

  // Warm espresso dark mode constants.
  static const Color darkBackground = Color(0xFF14100D);
  static const Color darkSurface = Color(0xFF1F1814);
  static const Color darkBorder = Color(0xFF3A2E26);
  static const Color darkInputFill = Color(0xFF2B211B);
  static const Color darkPrimaryText = Color(0xFFF5ECE2);
  static const Color darkSecondaryText = Color(0xFFBBA99B);
  static const Color darkAccent = Color(0xFFE09A4C);
  static const Color darkErrorBackground = Color(0xFF3A1E1B);
  static const Color darkErrorBorder = Color(0xFF6B352D);
  static const Color darkErrorText = Color(0xFFF5A69B);
}

/// Palet warna adaptif yang otomatis mengikuti Light / Dark mode aktif.
@immutable
class KostkuPalette extends ThemeExtension<KostkuPalette> {
  final Color background;
  final Color surface;
  final Color border;
  final Color inputFill;
  final Color primaryText;
  final Color secondaryText;
  final Color accent;
  final Color dotInactive;
  final Color bannerBackground;
  final Color bannerForeground;
  final Color buttonBackground;
  final Color buttonForeground;
  final Color errorBackground;
  final Color errorBorder;
  final Color errorText;

  const KostkuPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.inputFill,
    required this.primaryText,
    required this.secondaryText,
    required this.accent,
    required this.dotInactive,
    required this.bannerBackground,
    required this.bannerForeground,
    required this.buttonBackground,
    required this.buttonForeground,
    required this.errorBackground,
    required this.errorBorder,
    required this.errorText,
  });

  static const KostkuPalette light = KostkuPalette(
    background: KostkuColors.warmCream,
    surface: KostkuColors.ivoryCard,
    border: KostkuColors.cardBorder,
    inputFill: KostkuColors.softCreamInput,
    primaryText: KostkuColors.espressoBrown,
    secondaryText: KostkuColors.secondaryText,
    accent: KostkuColors.caramelAccent,
    dotInactive: KostkuColors.dotInactive,
    bannerBackground: KostkuColors.espressoBrown,
    bannerForeground: Colors.white,
    buttonBackground: KostkuColors.espressoBrown,
    buttonForeground: Colors.white,
    errorBackground: KostkuColors.errorBackground,
    errorBorder: KostkuColors.errorBorder,
    errorText: KostkuColors.errorText,
  );

  static const KostkuPalette dark = KostkuPalette(
    background: KostkuColors.darkBackground,
    surface: KostkuColors.darkSurface,
    border: KostkuColors.darkBorder,
    inputFill: KostkuColors.darkInputFill,
    primaryText: KostkuColors.darkPrimaryText,
    secondaryText: KostkuColors.darkSecondaryText,
    accent: KostkuColors.darkAccent,
    dotInactive: Color(0xFF5A4B40),
    bannerBackground: Color(0xFF2B211B),
    bannerForeground: KostkuColors.darkPrimaryText,
    buttonBackground: KostkuColors.darkAccent,
    buttonForeground: KostkuColors.espressoBrown,
    errorBackground: KostkuColors.darkErrorBackground,
    errorBorder: KostkuColors.darkErrorBorder,
    errorText: KostkuColors.darkErrorText,
  );

  @override
  KostkuPalette copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? inputFill,
    Color? primaryText,
    Color? secondaryText,
    Color? accent,
    Color? dotInactive,
    Color? bannerBackground,
    Color? bannerForeground,
    Color? buttonBackground,
    Color? buttonForeground,
    Color? errorBackground,
    Color? errorBorder,
    Color? errorText,
  }) {
    return KostkuPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      inputFill: inputFill ?? this.inputFill,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      accent: accent ?? this.accent,
      dotInactive: dotInactive ?? this.dotInactive,
      bannerBackground: bannerBackground ?? this.bannerBackground,
      bannerForeground: bannerForeground ?? this.bannerForeground,
      buttonBackground: buttonBackground ?? this.buttonBackground,
      buttonForeground: buttonForeground ?? this.buttonForeground,
      errorBackground: errorBackground ?? this.errorBackground,
      errorBorder: errorBorder ?? this.errorBorder,
      errorText: errorText ?? this.errorText,
    );
  }

  @override
  KostkuPalette lerp(ThemeExtension<KostkuPalette>? other, double t) {
    if (other is! KostkuPalette) return this;
    return KostkuPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      dotInactive: Color.lerp(dotInactive, other.dotInactive, t)!,
      bannerBackground:
          Color.lerp(bannerBackground, other.bannerBackground, t)!,
      bannerForeground:
          Color.lerp(bannerForeground, other.bannerForeground, t)!,
      buttonBackground:
          Color.lerp(buttonBackground, other.buttonBackground, t)!,
      buttonForeground:
          Color.lerp(buttonForeground, other.buttonForeground, t)!,
      errorBackground: Color.lerp(errorBackground, other.errorBackground, t)!,
      errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
    );
  }
}

extension KostkuThemeContext on BuildContext {
  KostkuPalette get kostkuColors =>
      Theme.of(this).extension<KostkuPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? KostkuPalette.dark
          : KostkuPalette.light);
}

/// Konfigurasi tema aplikasi Kostku (Light & Dark mode).
abstract class KostkuTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KostkuColors.warmCream,
      extensions: const [KostkuPalette.light],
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
      listTileTheme: const ListTileThemeData(
        textColor: KostkuColors.espressoBrown,
        iconColor: KostkuColors.espressoBrown,
      ),
      dividerTheme: const DividerThemeData(
        color: KostkuColors.cardBorder,
        thickness: 1,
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
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: KostkuColors.darkBackground,
      extensions: const [KostkuPalette.dark],
      colorScheme: const ColorScheme.dark(
        primary: KostkuColors.darkAccent,
        onPrimary: KostkuColors.espressoBrown,
        secondary: KostkuColors.darkAccent,
        onSecondary: KostkuColors.espressoBrown,
        surface: KostkuColors.darkSurface,
        onSurface: KostkuColors.darkPrimaryText,
        error: KostkuColors.darkErrorText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KostkuColors.darkBackground,
        foregroundColor: KostkuColors.darkPrimaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KostkuColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: KostkuColors.darkBorder),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: KostkuColors.darkPrimaryText,
        iconColor: KostkuColors.darkPrimaryText,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return KostkuColors.espressoBrown;
          }
          return KostkuColors.darkSecondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return KostkuColors.darkAccent;
          }
          return KostkuColors.darkInputFill;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return KostkuColors.darkAccent;
          }
          return KostkuColors.darkBorder;
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: KostkuColors.darkBorder,
        thickness: 1,
      ),
      iconTheme: const IconThemeData(
        color: KostkuColors.darkPrimaryText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KostkuColors.darkAccent,
          foregroundColor: KostkuColors.espressoBrown,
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
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KostkuColors.darkAccent,
          side: const BorderSide(color: KostkuColors.darkAccent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: KostkuColors.darkPrimaryText,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          color: KostkuColors.darkPrimaryText,
        ),
        bodySmall: TextStyle(
          color: KostkuColors.darkSecondaryText,
        ),
      ),
    );
  }
}

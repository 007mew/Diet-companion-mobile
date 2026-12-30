import 'package:flutter/material.dart';

class BalanceBiteTheme {
  static const Color lightPrimary = Color(0xFF005C55);
  static const Color lightPrimaryContainer = Color(0xFF0F766E);
  static const Color lightSecondaryContainer = Color(0xFFC5E6E1);
  static const Color lightOnSecondaryContainer = Color(0xFF1E3A36);
  static const Color lightSurface = Color(0xFFF7FAF8);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF1F4F3);
  static const Color lightOutlineVariant = Color(0xFFBDC9C6);

  static const Color darkPrimary = Color(0xFF80D5CB);
  static const Color darkOnPrimary = Color(0xFF003733);
  static const Color darkSecondaryContainer = Color(0xFF304E4B);
  static const Color darkOnSecondaryContainer = Color(0xFFC8E9E4);
  static const Color darkSurface = Color(0xFF101414);
  static const Color darkCard = Color(0xFF181C1C);
  static const Color darkOutlineVariant = Color(0xFF3E4947);

  static const Color warningContainer = Color(0xFFFFECD9);
  static const Color onWarningContainer = Color(0xFF522500);
  static const Color darkWarningContainer = Color(0xFF4A2810);
  static const Color darkOnWarningContainer = Color(0xFFFFDBCE);

  static const Color successContainer = Color(0xFFD1F4E6);
  static const Color onSuccessContainer = Color(0xFF053B2B);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: lightPrimary,
      brightness: Brightness.light,
    ).copyWith(
      primary: lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: lightPrimaryContainer,
      onPrimaryContainer: const Color(0xFFA3FAEF),
      secondary: const Color(0xFF466460),
      secondaryContainer: lightSecondaryContainer,
      onSecondaryContainer: lightOnSecondaryContainer,
      tertiary: const Color(0xFF7F4025),
      tertiaryContainer: const Color(0xFFFFDBCE),
      onTertiaryContainer: const Color(0xFF552007),
      surface: lightSurface,
      onSurface: const Color(0xFF181C1C),
      onSurfaceVariant: const Color(0xFF3E4947),
      outline: const Color(0xFF6E7977),
      outlineVariant: lightOutlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: Color(0xFF181C1C),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurfaceLow,
        indicatorColor: lightSecondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: lightOutlineVariant.withOpacity(0.7)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: darkPrimary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: darkPrimary,
      onPrimary: darkOnPrimary,
      primaryContainer: lightPrimaryContainer,
      onPrimaryContainer: const Color(0xFFA3FAEF),
      secondary: const Color(0xFFACCDC8),
      secondaryContainer: darkSecondaryContainer,
      onSecondaryContainer: darkOnSecondaryContainer,
      tertiary: const Color(0xFFFFB598),
      tertiaryContainer: const Color(0xFF9C573A),
      onTertiaryContainer: const Color(0xFFFFE5DB),
      surface: darkSurface,
      onSurface: const Color(0xFFE0E3E1),
      onSurfaceVariant: const Color(0xFFBDC9C6),
      outline: const Color(0xFF889391),
      outlineVariant: darkOutlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Color(0xFFE0E3E1),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkCard,
        indicatorColor: darkSecondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1C2020),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: darkOutlineVariant.withOpacity(0.7)),
        ),
      ),
    );
  }

  static RoundedRectangleBorder cardShape(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.outlineVariant;
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: borderColor.withOpacity(0.55)),
    );
  }

  static Color cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCard
        : lightCard;
  }
}

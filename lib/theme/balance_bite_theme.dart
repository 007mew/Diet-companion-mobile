import 'package:flutter/material.dart';

class AccentPreset {
  final String name;
  final Color lightSeed;
  final Color darkSeed;

  const AccentPreset({
    required this.name,
    required this.lightSeed,
    required this.darkSeed,
  });
}

class BalanceBiteTheme {
  static const List<AccentPreset> accentPresets = [
    AccentPreset(
      name: 'Aurora',
      lightSeed: Color(0xFF6D28D9),
      darkSeed: Color(0xFFA78BFA),
    ),
    AccentPreset(
      name: 'Coral',
      lightSeed: Color(0xFFE84824),
      darkSeed: Color(0xFFFF8A65),
    ),
    AccentPreset(
      name: 'Cobalt',
      lightSeed: Color(0xFF0057E7),
      darkSeed: Color(0xFF60A5FA),
    ),
    AccentPreset(
      name: 'Emerald',
      lightSeed: Color(0xFF059669),
      darkSeed: Color(0xFF34D399),
    ),
    AccentPreset(
      name: 'Solar',
      lightSeed: Color(0xFFD97706),
      darkSeed: Color(0xFFFBBF24),
    ),
    AccentPreset(
      name: 'Berry',
      lightSeed: Color(0xFFBE185D),
      darkSeed: Color(0xFFF472B6),
    ),
  ];

  static const Color lightSurface = Color(0xFFF4F6FB);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFEAEEF7);
  static const Color lightOutlineVariant = Color(0xFFD0D7E6);

  static const Color darkSurface = Color(0xFF0B0E14);
  static const Color darkCard = Color(0xFF141923);
  static const Color darkSurfaceLow = Color(0xFF1A2130);
  static const Color darkOutlineVariant = Color(0xFF2B3548);

  static const Color warningContainer = Color(0xFFFFE6D5);
  static const Color onWarningContainer = Color(0xFF6A2300);
  static const Color darkWarningContainer = Color(0xFF472110);
  static const Color darkOnWarningContainer = Color(0xFFFFCCB0);

  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color onSuccessContainer = Color(0xFF064E3B);

  // Vibrant, high-contrast domain colors
  static Color caloriesColor(bool dark) =>
      dark ? const Color(0xFFFF7B54) : const Color(0xFFE84824);
  static Color proteinColor(bool dark) =>
      dark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9);
  static Color hydrationColor(bool dark) =>
      dark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
  static Color movementColor(bool dark) =>
      dark ? const Color(0xFF34D399) : const Color(0xFF059669);
  static Color sleepColor(bool dark) =>
      dark ? const Color(0xFF818CF8) : const Color(0xFF4338CA);
  static Color weightColor(bool dark) =>
      dark ? const Color(0xFFF472B6) : const Color(0xFFBE185D);

  static const String uiFontFamily = 'Inter';
  static const String inputFontFamily = 'PlaypenSans';
  static const TextStyle inputTextStyle = TextStyle(
    fontFamily: inputFontFamily,
    fontSize: 15,
  );

  static ThemeData light({int accentIndex = 0}) {
    final idx = accentIndex.clamp(0, accentPresets.length - 1);
    final preset = accentPresets[idx];
    final baseScheme = ColorScheme.fromSeed(
      seedColor: preset.lightSeed,
      brightness: Brightness.light,
    );

    final scheme = baseScheme.copyWith(
      primary: preset.lightSeed,
      onPrimary: Colors.white,
      secondary: const Color(0xFFE84824),
      surface: lightSurface,
      onSurface: const Color(0xFF0F172A),
      onSurfaceVariant: const Color(0xFF475569),
      outlineVariant: lightOutlineVariant,
    );

    return _applySharedChrome(
      ThemeData(
        useMaterial3: true,
        fontFamily: uiFontFamily,
        colorScheme: scheme,
        scaffoldBackgroundColor: lightSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: lightSurface,
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: lightSurfaceLow,
          labelStyle: const TextStyle(fontFamily: inputFontFamily),
          floatingLabelStyle: const TextStyle(fontFamily: inputFontFamily),
          hintStyle: const TextStyle(fontFamily: inputFontFamily),
          helperStyle: const TextStyle(fontFamily: inputFontFamily),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: lightOutlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: lightOutlineVariant.withValues(alpha: 0.85)),
          ),
        ),
      ),
      scheme: scheme,
      isDark: false,
    );
  }

  static ThemeData dark({int accentIndex = 0}) {
    final idx = accentIndex.clamp(0, accentPresets.length - 1);
    final preset = accentPresets[idx];
    final baseScheme = ColorScheme.fromSeed(
      seedColor: preset.darkSeed,
      brightness: Brightness.dark,
    );

    final scheme = baseScheme.copyWith(
      primary: preset.darkSeed,
      onPrimary: const Color(0xFF0B0E14),
      secondary: const Color(0xFFFF7B54),
      surface: darkSurface,
      onSurface: const Color(0xFFF1F5F9),
      onSurfaceVariant: const Color(0xFF94A3B8),
      outlineVariant: darkOutlineVariant,
    );

    return _applySharedChrome(
      ThemeData(
        useMaterial3: true,
        fontFamily: uiFontFamily,
        colorScheme: scheme,
        scaffoldBackgroundColor: darkSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: darkSurface,
          foregroundColor: Color(0xFFF1F5F9),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkSurfaceLow,
          labelStyle: const TextStyle(fontFamily: inputFontFamily),
          floatingLabelStyle: const TextStyle(fontFamily: inputFontFamily),
          hintStyle: const TextStyle(fontFamily: inputFontFamily),
          helperStyle: const TextStyle(fontFamily: inputFontFamily),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: darkOutlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: darkOutlineVariant.withValues(alpha: 0.9)),
          ),
        ),
      ),
      scheme: scheme,
      isDark: true,
    );
  }

  static ThemeData _applySharedChrome(
    ThemeData base, {
    required ColorScheme scheme,
    required bool isDark,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return base.copyWith(
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
        },
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          animationDuration: const Duration(milliseconds: 220),
          splashFactory: InkSparkle.splashFactory,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          animationDuration: const Duration(milliseconds: 220),
          splashFactory: InkSparkle.splashFactory,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          animationDuration: const Duration(milliseconds: 220),
          splashFactory: InkSparkle.splashFactory,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          splashFactory: InkSparkle.splashFactory,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? darkCard : lightCard,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? darkCard : lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: scheme.primary.withValues(alpha: 0.30),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  static RoundedRectangleBorder cardShape(BuildContext context, {Color? accent}) {
    final borderColor =
        accent ?? Theme.of(context).colorScheme.outlineVariant;
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        color: borderColor.withValues(alpha: accent != null ? 0.35 : 0.7),
        width: accent != null ? 1.3 : 1.0,
      ),
    );
  }

  static Color cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCard
        : lightCard;
  }
}

import 'package:flutter/material.dart';

/// Hadahana colours: deep maroon with a temple-gold accent.
const Color brandMaroon = Color(0xFF7A1631);
const Color brandGold = Color(0xFFD4A537);

ThemeData buildTheme(Brightness b) {
  final scheme = ColorScheme.fromSeed(
    seedColor: brandMaroon,
    brightness: b,
    secondary: brandGold,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'NotoSansSinhala',
    brightness: b,
  );
  return base.copyWith(
    scaffoldBackgroundColor: b == Brightness.light ? const Color(0xFFFBF7F4) : scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: b == Brightness.light ? Colors.white : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: b == Brightness.light ? Colors.white : scheme.surfaceContainerHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'NotoSansSinhala', fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: b == Brightness.light ? Colors.white : scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        base.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

/// Gradient used on header cards.
LinearGradient headerGradient(ColorScheme s) => LinearGradient(
      colors: [brandMaroon, Color.lerp(brandMaroon, const Color(0xFF3B0A18), 0.6)!],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

/// Status colours used by porondam and palapala.
Color goodColor(ColorScheme s) => const Color(0xFF2E7D32);
Color averageColor(ColorScheme s) => const Color(0xFFB7791F);
Color badColor(ColorScheme s) => s.error;

import 'package:flutter/material.dart';

import 'look.dart';

/// Classic colours (still used in the PDF): deep maroon and temple gold.
const Color brandMaroon = Color(0xFF7A1631);
const Color brandGold = Color(0xFFD4A537);

/// [palette] and [text] default to the user's choice in Settings.
ThemeData buildTheme(Brightness b, {AppPalette? palette, TextSize? text}) {
  final pal = palette ?? AppLook.instance.palette;
  final size = text ?? AppLook.instance.textSize;
  final scheme = ColorScheme.fromSeed(
    seedColor: pal.seed,
    brightness: b,
    secondary: brandGold,
  );
  final plain = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'NotoSansSinhala',
    brightness: b,
  );
  // Sinhala letters are tall, so the default sizes look heavy: scale down.
  final base = plain.copyWith(
    textTheme: Typography.englishLike2021.merge(plain.textTheme).apply(fontSizeFactor: size.factor),
    primaryTextTheme: Typography.englishLike2021.merge(plain.primaryTextTheme).apply(fontSizeFactor: size.factor),
  );
  return base.copyWith(
    // Softer, roomier look: normal touch sizes, rounder cards.
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: b == Brightness.light ? const Color(0xFFF6F7FB) : scheme.surface,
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
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.35)),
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
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: TextStyle(fontFamily: 'NotoSansSinhala', fontSize: 15 * size.factor, fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: b == Brightness.light ? Colors.white : scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      height: 68,
      // Five tabs: keep labels small so "ප්‍රශ්න අහන්න" fits.
      labelTextStyle: WidgetStatePropertyAll(
        base.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

/// Gradient used on header cards (follows the chosen colour theme).
LinearGradient headerGradient(ColorScheme s) => LinearGradient(
      colors: [AppLook.instance.palette.top, AppLook.instance.palette.bottom],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

/// Status colours used by porondam and palapala.
Color goodColor(ColorScheme s) => const Color(0xFF2E7D32);
Color averageColor(ColorScheme s) => const Color(0xFFB7791F);
Color badColor(ColorScheme s) => s.error;

import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../settings/app_settings.dart';

/// Design tokens and theme helpers for UNO X's Hybrid visual direction:
/// classic vibrant card identity on a modern, dark premium table.
class UnoXTheme {
  UnoXTheme._();

  // Vibrant suit colours (high contrast against white borders & dark table).
  static const Color cardRed = Color(0xFFE53935);
  static const Color cardRedDark = Color(0xFFB71C1C);

  static const Color cardGreen = Color(0xFF2E9E47);
  static const Color cardGreenDark = Color(0xFF1B5E20);

  static const Color cardBlue = Color(0xFF1E88E5);
  static const Color cardBlueDark = Color(0xFF0D47A1);

  static const Color cardYellow = Color(0xFFFBC02D);
  static const Color cardYellowDark = Color(0xFFD87A00);

  static const Color wildBlack = Color(0xFF1E222B);
  static const Color wildCharcoal = Color(0xFF12151C);

  static const Color accentGold = Color(0xFFFFCA28);
  static const Color accentTeal = Color(0xFF26C6DA);
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFFB0B8C5);

  static const double cardRadius = 12.0;
  static const double panelRadius = 18.0;

  static Color suitColor(CardColour colour) {
    return switch (colour) {
      CardColour.red => cardRed,
      CardColour.green => cardGreen,
      CardColour.blue => cardBlue,
      CardColour.yellow => cardYellow,
    };
  }

  static Color suitDarkColor(CardColour colour) {
    return switch (colour) {
      CardColour.red => cardRedDark,
      CardColour.green => cardGreenDark,
      CardColour.blue => cardBlueDark,
      CardColour.yellow => cardYellowDark,
    };
  }

  static String suitLabel(CardColour colour) {
    return switch (colour) {
      CardColour.red => 'Red',
      CardColour.green => 'Green',
      CardColour.blue => 'Blue',
      CardColour.yellow => 'Yellow',
    };
  }

  static Color tableBackground(AppTableTheme tableTheme) {
    return switch (tableTheme) {
      AppTableTheme.obsidianSlate => const Color(0xFF0E131B),
      AppTableTheme.emeraldFelt => const Color(0xFF0B1F19),
    };
  }

  static Color tableCenterGlow(AppTableTheme tableTheme) {
    return switch (tableTheme) {
      AppTableTheme.obsidianSlate => const Color(0xFF1C2738),
      AppTableTheme.emeraldFelt => const Color(0xFF14382C),
    };
  }

  static Color surfacePanel(AppTableTheme tableTheme) {
    return switch (tableTheme) {
      AppTableTheme.obsidianSlate => const Color(0xFF18202C),
      AppTableTheme.emeraldFelt => const Color(0xFF122C24),
    };
  }

  static ThemeData materialTheme(AppTableTheme tableTheme) {
    final bg = tableBackground(tableTheme);
    final surface = surfacePanel(tableTheme);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.dark(
        primary: accentGold,
        secondary: accentTeal,
        surface: surface,
        onPrimary: Colors.black,
        onSurface: textPrimary,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: textPrimary,
        ),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentGold,
          foregroundColor: const Color(0xFF11141B),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: Color(0xFF475569), width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
    );
  }
}

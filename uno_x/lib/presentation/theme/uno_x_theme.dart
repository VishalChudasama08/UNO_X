import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../settings/app_settings.dart';

/// Shared colour palette, card tones, typography, and theme builders for UNO X.
///
/// Combines Candidate A's vibrant Royal Cobalt aesthetic with selectable dark
/// themes (`Royal Cobalt`, `Obsidian Slate`, `Emerald Felt`).
class UnoXTheme {
  const UnoXTheme._();

  // Suit primary & dark gradients (Candidate A high-contrast palette)
  static const Color cardRed = Color(0xFFF21B1B);
  static const Color cardRedDark = Color(0xFFAE0B0B);

  static const Color cardGreen = Color(0xFF3EC400);
  static const Color cardGreenDark = Color(0xFF1E8400);

  static const Color cardBlue = Color(0xFF0090D9);
  static const Color cardBlueDark = Color(0xFF005C9E);

  static const Color cardYellow = Color(0xFFFFCA14);
  static const Color cardYellowDark = Color(0xFFD98600);

  static const Color cardWildSurface = Color(0xFF1E242E);
  static const Color cardWildEdge = Color(0xFF0B0E14);

  // Neutral dark surfaces & cobalt panels
  static const Color obsidianBg = Color(0xFF0D1117);
  static const Color obsidianSurface = Color(0xFF171E29);
  static const Color obsidianFeltHighlight = Color(0xFF1E293B);

  static const Color emeraldBg = Color(0xFF071A14);
  static const Color emeraldSurface = Color(0xFF0E2C22);
  static const Color emeraldHighlight = Color(0xFF144234);

  static const Color royalCobaltBg = Color(0xFF012B61);
  static const Color royalCobaltSurface = Color(0xFF0B478C);
  static const Color royalCobaltHighlight = Color(0xFF014899);

  static const Color accentGold = Color(0xFFFFB72B);
  static const Color accentTeal = Color(0xFF38BDF8);
  static const Color panelBorderLight = Color(0xFFE2EAF4);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);

  static const double panelRadius = 20;

  static Color tableBackground(AppTableTheme theme) => switch (theme) {
    AppTableTheme.royalCobalt => royalCobaltBg,
    AppTableTheme.obsidianSlate => obsidianBg,
    AppTableTheme.emeraldFelt => emeraldBg,
  };

  static Color tableCenterGlow(AppTableTheme theme) => switch (theme) {
    AppTableTheme.royalCobalt => royalCobaltHighlight,
    AppTableTheme.obsidianSlate => obsidianFeltHighlight,
    AppTableTheme.emeraldFelt => emeraldHighlight,
  };

  static Color surfacePanel(AppTableTheme theme) => switch (theme) {
    AppTableTheme.royalCobalt => royalCobaltSurface,
    AppTableTheme.obsidianSlate => obsidianSurface,
    AppTableTheme.emeraldFelt => emeraldSurface,
  };

  static Color suitColor(CardColour colour) => switch (colour) {
    CardColour.red => cardRed,
    CardColour.green => cardGreen,
    CardColour.blue => cardBlue,
    CardColour.yellow => cardYellow,
  };

  static Color suitDarkColor(CardColour colour) => switch (colour) {
    CardColour.red => cardRedDark,
    CardColour.green => cardGreenDark,
    CardColour.blue => cardBlueDark,
    CardColour.yellow => cardYellowDark,
  };

  static String suitLabel(CardColour colour) => switch (colour) {
    CardColour.red => 'Red',
    CardColour.green => 'Green',
    CardColour.blue => 'Blue',
    CardColour.yellow => 'Yellow',
  };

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
        onSurface: textPrimary,
        onPrimary: const Color(0xFF0B1320),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF1F5F9),
          foregroundColor: const Color(0xFF0B3E7D),
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(48, 46),
          side: const BorderSide(color: Color(0xAAFFFFFF), width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.black.withValues(alpha: 0.28),
        selectedColor: accentGold,
        labelStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Color(0xFF0B1320),
          fontWeight: FontWeight.w900,
        ),
        side: const BorderSide(color: Colors.white24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

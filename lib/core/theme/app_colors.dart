import 'package:flutter/material.dart';

/// Centralized Santa Blue Winter & New Year 2027 color tokens for MABNA CARE.
///
/// Palette:
/// - Ice Blue (Primary)
/// - Soft Sky Blue (Backgrounds & Gradients)
/// - Deep Navy Blue (Strong Contrast & Key Elements)
/// - Snow White (Clean Surfaces & Cards)
/// - Silver & Icy Frost (Decorative Details & Borders)
/// - Santa Red (Small Accent Only)
abstract final class AppColors {
  // Brand Primary — Ice Blue
  static const Color primary = Color(0xFF2574D8);
  static const Color primaryLight = Color(0xFF56A3F5);
  static const Color primaryDark = Color(0xFF164F9E);

  // Deep Navy & Silver Winter Tokens
  static const Color deepNavy = Color(0xFF0C2244);
  static const Color silverFrost = Color(0xFFC7D8EC);
  static const Color silverFrostLight = Color(0xFFE3EEF9);
  static const Color silverFrostDark = Color(0xFF6B85A6);

  // Small Festive Accent — Santa Red (used sparingly)
  static const Color santaRed = Color(0xFFD13447);
  static const Color santaRedLight = Color(0xFFE95A6B);
  static const Color santaRedDark = Color(0xFFA82032);

  // Compatibility Aliases (mapped cleanly to Santa Blue Winter tokens)
  static const Color christmasRed = santaRed;
  static const Color christmasRedLight = santaRedLight;
  static const Color burgundy = deepNavy;
  static const Color champagneGold = silverFrost;
  static const Color champagneGoldLight = silverFrostLight;
  static const Color champagneGoldDark = silverFrostDark;
  static const Color coral = santaRed;
  static const Color sage = primaryLight;

  // Semantic Financial & Status Colors (Refined Muted Emerald & Warm Amber)
  static const Color success = Color(0xFF2E8B63); // Soft Muted Emerald
  static const Color successLight = Color(0xFF62C49A); // Calm Mint-Emerald for Dark Mode
  static const Color successDarkText = Color(0xFF1F6E4C); // Calm Deep Emerald for Light Mode

  static const Color emerald = success;
  static const Color emeraldLight = successLight;
  static const Color emeraldDarkText = successDarkText;

  static const Color amber = Color(0xFFC48832); // Soft Warm Amber
  static const Color amberLight = Color(0xFFE3B568); // Calm Sand-Gold for Dark Mode
  static const Color amberDarkText = Color(0xFF9A6518); // Calm Warm Amber for Light Mode

  static const Color danger = santaRed;
  static const Color dangerDarkText = santaRedDark;

  static const Color info = primary;
  static const Color disabled = Color(0xFFD3DFEE);

  // Expense Category Accents (Harmonized Ice & Navy Winter Palette)
  static const Color water = primaryLight;
  static const Color electricity = Color(0xFF3B82C4);
  static const Color elevator = Color(0xFF647D9B); // Cool Winter Silver-Slate
  static const Color cleaning = success;
  static const Color reserve = deepNavy;

  // Light Theme Surfaces — Soft Sky Blue & Snow White
  static const Color lightBg = Color(0xFFF2F8FF); // Soft Sky Snow
  static const Color lightBgTop = Color(0xFFE3F0FF); // Crisp Sky Blue Mist
  static const Color lightSurface = Color(0xFFEAF3FE); // Icy Sky Surface
  static const Color lightCard = Color(0xFFFFFFFF); // Pure Snow White
  static const Color lightCardElevated = Color(0xFFFAFDFF); // Frosted Snow
  static const Color lightBorder = Color(0xFFD4E3F5); // Silver Ice Border
  static const Color lightTextPrimary = Color(0xFF0C2244); // Deep Navy Ink
  static const Color lightTextSecondary = Color(0xFF566E8F); // Cool Winter Slate

  // Dark Theme Companion Surfaces — Deep Winter Navy & Frost Silver
  static const Color darkBg = Color(0xFF071326); // Deep Midnight Navy
  static const Color darkBgTop = Color(0xFF0C1D38); // Arctic Night Sky
  static const Color darkSurface = Color(0xFF0F2342); // Navy Surface
  static const Color darkCard = Color(0xFF142B4F); // Frosted Navy Card
  static const Color darkCardElevated = Color(0xFF1B3763); // Elevated Navy Card
  static const Color darkBorder = Color(0xFF284878); // Silver-Navy Border
  static const Color darkTextPrimary = Color(0xFFF5F9FF); // Snow White Text
  static const Color darkTextSecondary = Color(0xFF9CB4D4); // Frost Silver Text

  // Adaptive Surface & Typography Helpers
  static Color bg(bool isDark) => isDark ? darkBg : lightBg;
  static Color bgTop(bool isDark) => isDark ? darkBgTop : lightBgTop;
  static Color surface(bool isDark) => isDark ? darkSurface : lightSurface;
  static Color card(bool isDark) => isDark ? darkCard : lightCard;
  static Color cardElevated(bool isDark) =>
      isDark ? darkCardElevated : lightCardElevated;
  static Color border(bool isDark) => isDark ? darkBorder : lightBorder;
  static Color textPrimary(bool isDark) =>
      isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;

  // Semantic Financial Status Helpers
  static Color emeraldText(bool isDark) =>
      isDark ? successLight : successDarkText;
  static Color primaryText(bool isDark) =>
      isDark ? const Color(0xFF69B4FF) : primary;
  static Color dangerText(bool isDark) =>
      isDark ? santaRedLight : dangerDarkText;
  static Color warningText(bool isDark) =>
      isDark ? amberLight : amberDarkText;
  static Color goldText(bool isDark) =>
      isDark ? silverFrostLight : deepNavy;

  static Color onPrimaryAction(bool isDark) => Colors.white;
  static Color primaryActionBg(bool isDark) => isDark ? primaryLight : primary;
}

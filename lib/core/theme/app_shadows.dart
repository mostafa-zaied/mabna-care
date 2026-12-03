import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Refined icy elevation and subtle winter blue/silver accent shadows.
abstract final class AppShadows {
  static List<BoxShadow> card(bool isDark) => [
        BoxShadow(
          color: (isDark ? Colors.black : AppColors.deepNavy)
              .withValues(alpha: isDark ? 0.38 : 0.06),
          blurRadius: isDark ? 24 : 18,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> cardHover(bool isDark) => [
        BoxShadow(
          color: (isDark ? AppColors.primaryLight : AppColors.primary)
              .withValues(alpha: isDark ? 0.22 : 0.13),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> heroCard(bool isDark) => [
        BoxShadow(
          color: (isDark ? Colors.black : AppColors.deepNavy)
              .withValues(alpha: isDark ? 0.50 : 0.14),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> floatingNav(bool isDark) => [
        BoxShadow(
          color: (isDark ? Colors.black : AppColors.deepNavy)
              .withValues(alpha: isDark ? 0.52 : 0.12),
          blurRadius: 28,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> accentGlow(
    Color color, {
    required bool active,
    required bool isDark,
  }) =>
      [
        BoxShadow(
          color: color.withValues(
            alpha: active ? (isDark ? 0.34 : 0.24) : (isDark ? 0.10 : 0.06),
          ),
          blurRadius: active ? 20 : 10,
          offset: const Offset(0, 4),
        ),
      ];
}

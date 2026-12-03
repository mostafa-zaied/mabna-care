import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';

/// Standard architectural surface card used across all screens,
/// enhanced with a subtle champagne-gold frost hover micro-interaction.
class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.borderRadius = AppRadius.lg,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = widget.borderColor ?? AppColors.border(isDark);
    final activeBorder = _hovered
        ? (widget.borderColor ??
            AppColors.primaryLight.withValues(alpha: isDark ? 0.55 : 0.48))
        : defaultBorder;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: widget.padding ?? const EdgeInsetsDirectional.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.card(isDark),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: activeBorder),
          boxShadow: _hovered
              ? AppShadows.cardHover(isDark)
              : AppShadows.card(isDark),
        ),
        child: widget.child,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../seasonal/winter_village_widgets.dart';

class BusyOverlay extends StatelessWidget {
  final bool busy;
  final bool isDark;
  final Widget child;

  const BusyOverlay({
    super.key,
    required this.busy,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (busy)
          Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.34),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.card(isDark),
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(
                        color: AppColors.primaryLight.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const FestiveLoadingSpinner(size: 36),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

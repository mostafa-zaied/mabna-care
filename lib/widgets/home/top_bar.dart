import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../cubit/building_cubit.dart';
import '../../cubit/building_state.dart';
import '../../models/building_models.dart';

class TopBar extends StatelessWidget {
  final BuildingCubit cubit;
  final BuildingState state;
  final MonthBill month;
  final VoidCallback onToggleAdmin;

  const TopBar({
    super.key,
    required this.cubit,
    required this.state,
    required this.month,
    required this.onToggleAdmin,
  });

  static String _cleanLabel(String text) => text
      .replaceAll('🛡️', '')
      .replaceAll('⚙️', '')
      .replaceAll('✖️', '')
      .replaceAll('✕', '')
      .replaceAll('✓', '')
      .trim();

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = state.isDarkMode;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.lightBorder,
        ),
        boxShadow: AppShadows.card(isDark),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          // Brand identity (compact single-row)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.deepNavy, AppColors.primary],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                  boxShadow: AppShadows.accentGlow(
                    AppColors.primary,
                    active: false,
                    isDark: isDark,
                  ),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _SecretAdminTitle(
                title: s.appTitle,
                style: AppTypography.headline.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary(isDark),
                ),
                onSecretTap: onToggleAdmin,
              ),
            ],
          ),

          // Right cluster: Month selector pill + Admin edit capsule
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsetsDirectional.only(
                  start: 10,
                  end: 6,
                  top: 3,
                  bottom: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.border(isDark)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 14,
                      color: AppColors.primaryText(isDark),
                    ),
                    const SizedBox(width: 5),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: state.selectedMonthIndex,
                        isDense: true,
                        dropdownColor: AppColors.cardElevated(isDark),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: AppColors.textSecondary(isDark),
                        ),
                        style: AppTypography.caption.copyWith(
                          fontSize: 12,
                          color: AppColors.textPrimary(isDark),
                          fontWeight: FontWeight.w800,
                        ),
                        items: List.generate(state.months.length, (i) {
                          final item = state.months[i];
                          return DropdownMenuItem(
                            value: i,
                            child: Text(s.monthOption(item.monthNum, item.yearNum)),
                          );
                        }),
                        onChanged: (idx) {
                          if (idx != null) cubit.selectMonth(idx);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isAdminAuthenticated) ...[
                const SizedBox(width: AppSpacing.xs),
                InkWell(
                  onTap: onToggleAdmin,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: state.isAdminOpen
                          ? AppColors.primary.withValues(alpha: 0.18)
                          : AppColors.surface(isDark),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: state.isAdminOpen
                            ? AppColors.primary.withValues(alpha: 0.45)
                            : AppColors.border(isDark),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          state.isAdminOpen ? Icons.check_rounded : Icons.tune_rounded,
                          size: 14,
                          color: state.isAdminOpen
                              ? AppColors.primaryText(isDark)
                              : AppColors.textSecondary(isDark),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _cleanLabel(state.isAdminOpen ? s.closeBtn : s.editBtn),
                          style: AppTypography.caption.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: state.isAdminOpen
                                ? AppColors.primaryText(isDark)
                                : AppColors.textPrimary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SecretAdminTitle extends StatefulWidget {
  final String title;
  final TextStyle style;
  final VoidCallback onSecretTap;

  const _SecretAdminTitle({
    required this.title,
    required this.style,
    required this.onSecretTap,
  });

  @override
  State<_SecretAdminTitle> createState() => _SecretAdminTitleState();
}

class _SecretAdminTitleState extends State<_SecretAdminTitle> {
  int _tapCount = 0;
  DateTime? _lastTapAt;

  void _handleTap() {
    final now = DateTime.now();
    if (_lastTapAt == null || now.difference(_lastTapAt!) > const Duration(seconds: 2)) {
      _tapCount = 0;
    }
    _lastTapAt = now;
    _tapCount++;
    if (_tapCount >= 5) {
      _tapCount = 0;
      _lastTapAt = null;
      widget.onSecretTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: Text(
        widget.title,
        style: widget.style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

class ApartmentCard extends StatefulWidget {
  final int aptNum;
  final String label;
  final String amountText;
  final String paidLabel;
  final String pendingLabel;
  final String? overdueLabel;
  final bool isPaid;
  final bool isOverdue;
  final bool hasReceipt;
  final String? extraBadgeText;
  final IconData? lockIcon;
  final Color? lockIconColor;
  final VoidCallback onTap;

  const ApartmentCard({
    super.key,
    required this.aptNum,
    required this.label,
    required this.amountText,
    required this.paidLabel,
    required this.pendingLabel,
    this.overdueLabel,
    required this.isPaid,
    this.isOverdue = false,
    required this.hasReceipt,
    this.extraBadgeText,
    this.lockIcon,
    this.lockIconColor,
    required this.onTap,
  });

  @override
  State<ApartmentCard> createState() => _ApartmentCardState();
}

class _ApartmentCardState extends State<ApartmentCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overdue = !widget.isPaid && widget.isOverdue;
    final accentColor = widget.isPaid
        ? AppColors.emerald
        : (overdue ? AppColors.danger : AppColors.amber);

    final borderColor = widget.isPaid
        ? (isDark
            ? AppColors.successLight.withValues(alpha: _hovering ? 0.90 : 0.58)
            : AppColors.emerald.withValues(alpha: _hovering ? 0.90 : 0.65))
        : (overdue
            ? (isDark
                ? AppColors.santaRedLight.withValues(alpha: _hovering ? 0.95 : 0.70)
                : AppColors.danger.withValues(alpha: _hovering ? 0.95 : 0.72))
            : (isDark
                ? AppColors.amberLight.withValues(alpha: _hovering ? 0.90 : 0.58)
                : AppColors.amber.withValues(alpha: _hovering ? 0.90 : 0.60)));

    final bgColor = widget.isPaid
        ? (isDark ? const Color(0xFF103023) : const Color(0xFFE7F8EE))
        : (overdue
            ? (isDark ? const Color(0xFF36161E) : const Color(0xFFFDECEC))
            : (isDark ? const Color(0xFF2D2312) : const Color(0xFFFFF6E5)));

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: _hovering ? Matrix4.translationValues(0.0, -2.0, 0.0) : Matrix4.identity(),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.sm + 2,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: borderColor,
                width: _hovering ? 1.9 : 1.5,
              ),
              boxShadow: _hovering
                  ? AppShadows.accentGlow(accentColor, active: true, isDark: isDark)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top row: Full apartment label + clean status circle icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          widget.label,
                          style: AppTypography.title.copyWith(
                            color: AppColors.textPrimary(isDark),
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    if (widget.lockIcon != null) ...[
                      Icon(
                        widget.lockIcon,
                        size: 14,
                        color: widget.lockIconColor ?? AppColors.textSecondary(isDark),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (widget.isPaid)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.success : AppColors.emerald,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      )
                    else if (overdue)
                      Tooltip(
                        message: widget.overdueLabel ?? widget.pendingLabel,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.priority_high_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      )
                    else
                      Tooltip(
                        message: widget.pendingLabel,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: AppColors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),

                // Bottom row: Amount or Paid state + optional extra badge / receipt indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        widget.isPaid
                            ? widget.paidLabel.replaceAll('✅', '').trim()
                            : widget.amountText,
                        style: (widget.isPaid ? AppTypography.label : AppTypography.statAmount)
                            .copyWith(
                          fontSize: widget.isPaid ? 12.5 : 14.5,
                          fontWeight: FontWeight.w800,
                          color: widget.isPaid
                              ? AppColors.emeraldText(isDark)
                              : (overdue
                                  ? AppColors.dangerText(isDark)
                                  : AppColors.warningText(isDark)),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (overdue && widget.overdueLabel != null && widget.extraBadgeText == null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: isDark ? 0.18 : 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            widget.overdueLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dangerText(isDark),
                            ),
                          ),
                        ),
                      ),
                    if (widget.extraBadgeText != null && !widget.isPaid)
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: isDark ? 0.16 : 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: AppColors.amber.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          widget.extraBadgeText!,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warningText(isDark),
                          ),
                        ),
                      ),
                    if (widget.hasReceipt)
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 14,
                        color: AppColors.emeraldText(isDark).withValues(alpha: 0.8),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

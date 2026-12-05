import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../cubit/building_cubit.dart';
import '../../cubit/building_state.dart';
import '../../models/building_models.dart';
import '../dialogs/apartment_payment_dialog.dart';
import '../dialogs/extra_charges_dialog.dart';
import '../dialogs/smart_reminder_dialog.dart';
import 'apartment_card.dart';

class ApartmentsGrid extends StatefulWidget {
  final BuildingState state;
  final MonthBill month;
  final ValueChanged<int> onTapApartment;

  const ApartmentsGrid({
    super.key,
    required this.state,
    required this.month,
    required this.onTapApartment,
  });

  @override
  State<ApartmentsGrid> createState() => _ApartmentsGridState();
}

class _ApartmentsGridState extends State<ApartmentsGrid> {
  /// 0 = Active monthly apartments, 1 = Closed/non-monthly apartments
  int _selectedTab = 0;

  List<int> _activeAptNums(BuildingState state, MonthBill month) {
    final closedSet = state.closedAptNums.toSet();
    final maxClosed =
        closedSet.isEmpty ? 0 : closedSet.reduce((a, b) => a > b ? a : b);
    final totalApts = (month.aptsCount + closedSet.length) > maxClosed
        ? (month.aptsCount + closedSet.length)
        : maxClosed;
    return [
      for (int i = 1; i <= totalApts; i++)
        if (!closedSet.contains(i)) i,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final month = widget.month;
    final s = state.s;
    final isDark = state.isDarkMode;
    final activeAptNums = _activeAptNums(state, month);
    final activeCount = activeAptNums.length;
    final paidCount =
        activeAptNums.where((n) => month.payments.containsKey(n)).length;
    final unpaidActiveApts =
        activeAptNums.where((n) => !month.payments.containsKey(n)).toList();

    // Top 3 earliest payers in this month (sorted by paidAt ascending)
    final sortedPaidEntries = activeAptNums
        .where((n) => month.payments.containsKey(n))
        .map((n) => (aptNum: n, paidAt: month.payments[n]!.paidAt))
        .toList()
      ..sort((a, b) => a.paidAt.compareTo(b.paidAt));
    final topEarlyPayers = sortedPaidEntries.take(3).toList();
    final earlyRankMap = <int, int>{
      for (int i = 0; i < topEarlyPayers.length; i++)
        topEarlyPayers[i].aptNum: i + 1,
    };
    final progress =
        activeCount > 0 ? (paidCount / activeCount).clamp(0.0, 1.0) : 0.0;
    final effectiveTab = state.closedAptNums.isEmpty ? 0 : _selectedTab;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border(isDark)),
        boxShadow: AppShadows.card(isDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Title + Admin Special Fee + Passcode counter + Paid counter
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primary
                          .withValues(alpha: isDark ? 0.14 : 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      Icons.grid_view_rounded,
                      size: 16,
                      color: AppColors.primaryText(isDark),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    s.tapAptTitle,
                    style: AppTypography.headline.copyWith(
                      fontSize: 15,
                      color: AppColors.textPrimary(isDark),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (state.isAdminAuthenticated)
                    InkWell(
                      onTap: () => showExtraChargesDialog(
                        context: context,
                        cubit: context.read<BuildingCubit>(),
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amber
                              .withValues(alpha: isDark ? 0.18 : 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: AppColors.amber.withValues(alpha: 0.40),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              s.specialFeeBtn,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.amber,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (state.isAdminAuthenticated && unpaidActiveApts.isNotEmpty)
                    InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      onTap: () => showSmartReminderDialog(
                        context: context,
                        cubit: context.read<BuildingCubit>(),
                        state: state,
                        month: month,
                        unpaidAptNums: unpaidActiveApts,
                      ),
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary
                              .withValues(alpha: isDark ? 0.20 : 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.40),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_active_outlined,
                              size: 13.5,
                              color: AppColors.primaryText(isDark),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              s.smartReminderBtn(unpaidActiveApts.length),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primaryText(isDark),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emerald
                          .withValues(alpha: isDark ? 0.14 : 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Text(
                      s.paidCounter(paidCount, month.aptsCount),
                      style: AppTypography.label.copyWith(
                        color: AppColors.emeraldText(isDark),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // 2-Tab Switcher: Active (13) vs Closed (5)
          if (state.closedAptNums.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface(isDark),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border(isDark)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabBtn(
                      label: s.aptsTabActive,
                      count: activeCount,
                      selected: effectiveTab == 0,
                      isAmber: false,
                      isDark: isDark,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _tabBtn(
                      label: s.aptsTabClosed,
                      count: state.closedAptNums.length,
                      selected: effectiveTab == 1,
                      isAmber: true,
                      isDark: isDark,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (effectiveTab == 0) ...[
            // Sleek Collection Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppColors.surface(isDark),
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress >= 1.0 ? AppColors.emerald : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Top 3 Early Payers Podium Strip
            if (topEarlyPayers.isNotEmpty) ...[
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.sm + 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: isDark
                        ? [
                            const Color(0xFF1A2A42),
                            const Color(0xFF142238),
                          ]
                        : [
                            const Color(0xFFF6FAFF),
                            const Color(0xFFFFFBF2),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.amber.withValues(alpha: isDark ? 0.34 : 0.30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.amber.withValues(alpha: isDark ? 0.22 : 0.14),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Icon(
                            Icons.workspace_premium_rounded,
                            size: 15,
                            color: AppColors.warningText(isDark),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          s.earlyPayersTitle,
                          style: AppTypography.label.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary(isDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        for (int i = 0; i < topEarlyPayers.length; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: Builder(
                              builder: (_) {
                                final medal = i == 0 ? '🥇' : (i == 1 ? '🥉' : '🥈');
                                final rankLabel = i == 0
                                    ? s.earlyRank1Short
                                    : (i == 1 ? s.earlyRank2Short : s.earlyRank3Short);
                                final accent = i == 0
                                    ? const Color(0xFFD49B2A)
                                    : (i == 1
                                        ? const Color(0xFF7B8FA6)
                                        : const Color(0xFFB87344));
                                return Container(
                                  padding: const EdgeInsetsDirectional.symmetric(
                                    horizontal: 6,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.card(isDark),
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                    border: Border.all(
                                      color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
                                      width: i == 0 ? 1.3 : 1.0,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        medal,
                                        style: const TextStyle(fontSize: 18, height: 1.1),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        rankLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? accent.withValues(alpha: 0.95)
                                              : accent,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          state.aptLabel(topEarlyPayers[i].aptNum),
                                          maxLines: 1,
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary(isDark),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // Active Apartments Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 600
                    ? 4
                    : (constraints.maxWidth >= 420 ? 3 : 2);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activeAptNums.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisExtent: 74,
                  ),
                  itemBuilder: (context, idx) {
                    final aptNum = activeAptNums[idx];
                    final payment = month.payments[aptNum];
                    final isPaid = payment != null;

                    final extraTotal = month.extraTotalFor(aptNum);
                    final specialDue = state.specialAptFees
                        .where((f) => f.aptNum == aptNum && !f.isPaid)
                        .fold<double>(0, (sum, f) => sum + f.amount)
                        .round();
                    final combinedExtra = extraTotal + specialDue;

                    IconData? lockIcon;
                    Color? lockIconColor;
                    if (state.requireAptPassOnOpen) {
                      final unlockedHere = state.myAptNum == aptNum &&
                          state.savedAptPass != null &&
                          state.savedAptPass!.isNotEmpty;
                      final hasPass =
                          state.apartmentHasPasscode[aptNum] ?? false;
                      if (unlockedHere && hasPass) {
                        lockIcon = Icons.lock_open_rounded;
                        lockIconColor = AppColors.emeraldText(isDark);
                      } else if (hasPass) {
                        lockIcon = Icons.lock_rounded;
                        lockIconColor = state.isAdminAuthenticated
                            ? AppColors.emeraldText(isDark)
                            : AppColors.textSecondary(isDark);
                      } else {
                        lockIcon = Icons.vpn_key_outlined;
                        lockIconColor = AppColors.amber;
                      }
                    }
                    final earlyRank = earlyRankMap[aptNum];
                    final earlyTooltip = earlyRank == 1
                        ? s.earlyPayerRank1
                        : (earlyRank == 2
                            ? s.earlyPayerRank2
                            : (earlyRank == 3 ? s.earlyPayerRank3 : null));
                    return ApartmentCard(
                      aptNum: aptNum,
                      label: state.aptLabel(aptNum),
                      amountText: s.currency(month.dueFor(aptNum) + specialDue),
                      paidLabel: s.paidBadge,
                      pendingLabel: s.pendingPaymentBadge,
                      overdueLabel: s.overdueBadge,
                      isPaid: isPaid,
                      isOverdue: !isPaid && month.isPastDue,
                      hasReceipt: payment?.receiptUrl != null,
                      extraBadgeText: combinedExtra > 0
                          ? s.extraBadge(combinedExtra)
                          : null,
                      lockIcon: lockIcon,
                      lockIconColor: lockIconColor,
                      earlyPayerRank: earlyRank,
                      earlyPayerTooltip: earlyTooltip,
                      onTap: () => widget.onTapApartment(aptNum),
                    );
                  },
                );
              },
            ),
          ] else ...[
            // Closed Apartments Tab (14..18)
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: isDark ? 0.12 : 0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.amber.withValues(alpha: 0.30),
                ),
              ),
              child: Text(
                s.closedAptsInfoBanner,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary(isDark),
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final aptNum in state.closedAptNums) ...[
              _buildClosedAptCard(
                context: context,
                aptNum: aptNum,
                state: state,
                isDark: isDark,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildClosedAptCard({
    required BuildContext context,
    required int aptNum,
    required BuildingState state,
    required bool isDark,
  }) {
    final s = state.s;
    final cubit = context.read<BuildingCubit>();
    final fees = state.specialAptFees.where((f) => f.aptNum == aptNum).toList();
    final extraCharges = widget.month.extraChargesFor(aptNum);
    final extraSum = widget.month.extraTotalFor(aptNum);
    final pendingSum = fees
            .where((f) => !f.isPaid)
            .fold<double>(0, (sum, f) => sum + f.amount)
            .round() +
        extraSum;
    final hasDue = pendingSum > 0;
    final accent = hasDue ? AppColors.amber : AppColors.emeraldText(isDark);

    IconData? lockIcon;
    Color? lockIconColor;
    if (state.requireAptPassOnOpen) {
      final unlockedHere = state.myAptNum == aptNum &&
          state.savedAptPass != null &&
          state.savedAptPass!.isNotEmpty;
      final hasPass = state.apartmentHasPasscode[aptNum] ?? false;
      if (unlockedHere && hasPass) {
        lockIcon = Icons.lock_open_rounded;
        lockIconColor = AppColors.emeraldText(isDark);
      } else if (hasPass) {
        lockIcon = Icons.lock_rounded;
        lockIconColor = state.isAdminAuthenticated
            ? AppColors.emeraldText(isDark)
            : AppColors.textSecondary(isDark);
      } else {
        lockIcon = Icons.vpn_key_outlined;
        lockIconColor = AppColors.amber;
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: state.requireAptPassOnOpen
            ? () => showClosedApartmentPasscodeDialog(
                  context: context,
                  cubit: cubit,
                  state: state,
                  aptNum: aptNum,
                )
            : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: (hasDue ? AppColors.amber : AppColors.emerald)
                .withValues(alpha: isDark ? 0.07 : 0.05),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: (hasDue ? AppColors.amber : AppColors.emerald)
                  .withValues(alpha: 0.32),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                state.aptLabel(aptNum),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary(isDark),
                                ),
                              ),
                            ),
                            if (lockIcon != null) ...[
                              const SizedBox(width: 6),
                              Icon(
                                lockIcon,
                                size: 15,
                                color: lockIconColor,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasDue
                              ? s.closedAptDueLabel(s.currency(pendingSum))
                              : s.closedAptClearLabel,
                          style: AppTypography.caption.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              if (state.isAdminAuthenticated) ...[
                InkWell(
                  onTap: state.busy
                      ? null
                      : () => cubit.setApartmentClosed(aptNum, false),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emerald
                          .withValues(alpha: isDark ? 0.16 : 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.home_outlined,
                          size: 13,
                          color: AppColors.emeraldText(isDark),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          s.convertToActiveBtn,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emeraldText(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Tooltip(
                message: s.aptStatusClosed,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: isDark ? 0.14 : 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: AppColors.amber.withValues(alpha: 0.32),
                    ),
                  ),
                  child: const Icon(
                    Icons.no_meeting_room_outlined,
                    size: 16,
                    color: AppColors.amber,
                  ),
                ),
              ),
            ],
          ),
          if (extraCharges.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final charge in extraCharges) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 5),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.border(isDark)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '• ${charge.reason} (${s.currency(charge.amount.round())})',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textPrimary(isDark),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (state.isAdminAuthenticated) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: state.busy
                            ? null
                            : () => cubit.deleteExtraCharge(charge.id),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.dangerText(isDark),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
          if (fees.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final fee in fees) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 5),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.border(isDark)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '• ${fee.label} (${s.currency(fee.amount.round())})',
                        style: AppTypography.caption.copyWith(
                          color: fee.isPaid
                              ? AppColors.textSecondary(isDark)
                              : AppColors.textPrimary(isDark),
                          fontWeight: FontWeight.w700,
                          decoration: fee.isPaid
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (fee.isPaid) ...[
                      Text(
                        s.specialFeePaidTag,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          color: AppColors.emeraldText(isDark),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (state.isAdminAuthenticated) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: s.deleteTooltip,
                          child: InkWell(
                            onTap: state.busy
                                ? null
                                : () => cubit.deleteSpecialAptFee(fee.id),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 16,
                                color: AppColors.dangerText(isDark),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ] else if (state.isAdminAuthenticated) ...[
                      InkWell(
                        onTap: state.busy
                            ? null
                            : () => cubit.collectSpecialAptFee(fee.id),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s.specialFeeCollectBtn,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: state.busy
                            ? null
                            : () => cubit.deleteSpecialAptFee(fee.id),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.dangerText(isDark),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
        ),
      ),
    );
  }

  Widget _tabBtn({
    required String label,
    required int count,
    required bool selected,
    required bool isAmber,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final bg = !selected
        ? Colors.transparent
        : (isAmber ? AppColors.amber : AppColors.primaryActionBg(isDark));
    final fg = !selected
        ? AppColors.textSecondary(isDark)
        : (isAmber ? const Color(0xFF0F172A) : AppColors.onPrimaryAction(isDark));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? fg.withValues(alpha: 0.16)
                      : AppColors.card(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$count',
                  style: AppTypography.caption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/image_compressor.dart';
import '../../cubit/building_cubit.dart';
import '../../cubit/building_state.dart';
import '../../models/building_models.dart';
import '../common/expense_stat_card.dart';
import '../common/zoomable_image_view.dart';
import 'admin_edit_panel.dart';

class BillSummaryCard extends StatelessWidget {
  final BuildingCubit cubit;
  final BuildingState state;
  final MonthBill month;
  final TextEditingController waterCtrl;
  final TextEditingController elecCtrl;
  final TextEditingController elevCtrl;
  final TextEditingController cleanCtrl;
  final TextEditingController aptsCtrl;
  final TextEditingController dueDayCtrl;
  final VoidCallback onFieldChanged;

  const BillSummaryCard({
    super.key,
    required this.cubit,
    required this.state,
    required this.month,
    required this.waterCtrl,
    required this.elecCtrl,
    required this.elevCtrl,
    required this.cleanCtrl,
    required this.aptsCtrl,
    required this.dueDayCtrl,
    required this.onFieldChanged,
  });

  static const List<Color> _customAccentColors = [
    AppColors.primary,
    AppColors.deepNavy,
    Color(0xFF0E8FA8),
    AppColors.santaRed,
  ];

  Future<void> _showAddCustomExpenseDialog(BuildContext context) async {
    final s = state.s;
    final isDark = state.isDarkMode;
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();

    final result = await showDialog<({String name, double amount})>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card(isDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Row(
          children: [
            Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primaryText(isDark),
              size: 20,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                s.addCustomExpenseTitle,
                style: AppTypography.headline.copyWith(
                  fontSize: 15,
                  color: AppColors.textPrimary(isDark),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: s.customExpenseNameLabel,
                hintText: s.customExpenseNameHint,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              ],
              decoration: InputDecoration(
                labelText: s.customExpenseAmountLabel,
                hintText: '0',
              ),
              onSubmitted: (_) {
                final cleanName = nameCtrl.text.trim();
                if (cleanName.isNotEmpty) {
                  Navigator.pop(ctx, (
                    name: cleanName,
                    amount: double.tryParse(amountCtrl.text.trim()) ?? 0,
                  ));
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () {
              final cleanName = nameCtrl.text.trim();
              if (cleanName.isEmpty) return;
              Navigator.pop(ctx, (
                name: cleanName,
                amount: double.tryParse(amountCtrl.text.trim()) ?? 0,
              ));
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(s.addBtn),
          ),
        ],
      ),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      nameCtrl.dispose();
      amountCtrl.dispose();
    });

    if (result != null) {
      await cubit.addCustomExpense(name: result.name, amount: result.amount);
    }
  }

  Future<void> _showRenameExpenseDialog(
    BuildContext context, {
    required String currentName,
    required Future<void> Function(String newName) onSave,
  }) async {
    final s = state.s;
    final isDark = state.isDarkMode;
    final nameCtrl = TextEditingController(text: currentName);

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card(isDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Row(
          children: [
            Icon(
              Icons.edit_rounded,
              color: AppColors.primaryText(isDark),
              size: 20,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                s.renameExpenseTitle,
                style: AppTypography.headline.copyWith(
                  fontSize: 15,
                  color: AppColors.textPrimary(isDark),
                ),
              ),
            ),
          ],
        ),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: s.customExpenseNameLabel,
            hintText: s.customExpenseNameHint,
          ),
          onSubmitted: (_) {
            final clean = nameCtrl.text.trim();
            if (clean.isNotEmpty) Navigator.pop(ctx, clean);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () {
              final clean = nameCtrl.text.trim();
              if (clean.isEmpty) return;
              Navigator.pop(ctx, clean);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(s.saveAll),
          ),
        ],
      ),
    );

    Future.delayed(const Duration(milliseconds: 300), nameCtrl.dispose);

    if (newName != null && newName != currentName) {
      await onSave(newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = state.isDarkMode;
    final isAptsHighlighted = state.highlightedKey == 'apts';

    final waterLabel = month.coreLabel('water', s.waterLabel);
    final elecLabel = month.coreLabel('elec', s.elecLabel);
    final elevLabel = month.coreLabel('elev', s.elevLabel);
    final cleanLabel = month.coreLabel('clean', s.cleanLabel);

    final bentoItems = <({
      String label,
      String value,
      Color color,
      IconData icon,
      bool highlighted,
    })>[
      if (!month.isCoreHidden('water'))
        (
          label: waterLabel,
          value: s.currency(month.water.toInt()),
          color: AppColors.water,
          icon: Icons.water_drop_outlined,
          highlighted: state.highlightedKey == 'water',
        ),
      if (!month.isCoreHidden('elec'))
        (
          label: elecLabel,
          value: s.currency(month.elec.toInt()),
          color: AppColors.electricity,
          icon: Icons.bolt_outlined,
          highlighted: state.highlightedKey == 'elec',
        ),
      if (!month.isCoreHidden('elev'))
        (
          label: elevLabel,
          value: s.currency(month.elev.toInt()),
          color: AppColors.elevator,
          icon: Icons.elevator_outlined,
          highlighted: state.highlightedKey == 'elev',
        ),
      if (!month.isCoreHidden('clean'))
        (
          label: cleanLabel,
          value: s.currency(month.clean.toInt()),
          color: AppColors.cleaning,
          icon: Icons.cleaning_services_outlined,
          highlighted: state.highlightedKey == 'clean',
        ),
      for (int i = 0; i < month.customExpenses.length; i++)
        (
          label: month.customExpenses[i].name,
          value: s.currency(month.customExpenses[i].amount.toInt()),
          color: _customAccentColors[i % _customAccentColors.length],
          icon: Icons.receipt_long_outlined,
          highlighted: false,
        ),
    ];

    final hasWaterReceipt =
        (month.waterReceiptUrl != null && month.waterReceiptUrl!.isNotEmpty) ||
            month.waterLocalBytes != null;
    final hasElecReceipt =
        (month.elecReceiptUrl != null && month.elecReceiptUrl!.isNotEmpty) ||
            month.elecLocalBytes != null;
    final hasReceiptsBar =
        state.isAdminAuthenticated || hasWaterReceipt || hasElecReceipt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Unified Frosted Bento Card (Bill Summary + Due Date + Utility Breakdown)
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: AppColors.card(isDark),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: isAptsHighlighted
                  ? AppColors.primary
                  : (isDark
                      ? AppColors.silverFrost.withValues(alpha: 0.24)
                      : AppColors.lightBorder),
              width: isAptsHighlighted ? 1.6 : 1.0,
            ),
            boxShadow: isAptsHighlighted
                ? AppShadows.accentGlow(AppColors.primary, active: true, isDark: isDark)
                : AppShadows.heroCard(isDark),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Bento Top Section: Title + Due Date Pill + Share Amount + Total Box
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: isDark
                        ? [
                            AppColors.primary.withValues(alpha: 0.16),
                            AppColors.darkCard,
                          ]
                        : [
                            AppColors.primary.withValues(alpha: 0.09),
                            const Color(0xFFFAFDFF),
                          ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryLight,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Text(
                              s.billTitle(month.monthNum),
                              style: AppTypography.headline.copyWith(
                                fontSize: 15.5,
                                color: AppColors.textPrimary(isDark),
                              ),
                            ),
                          ],
                        ),
                        if (month.hasDueDate && month.unpaidCount > 0)
                          Builder(
                            builder: (_) {
                              final pastDue = month.isPastDue;
                              final now = DateTime.now();
                              final today = DateTime(now.year, now.month, now.day);
                              final dueDate = DateTime(
                                month.yearNum,
                                month.monthNum,
                                month.dueDay,
                              );
                              final daysLeft = dueDate.difference(today).inDays;
                              final isUrgent = !pastDue && daysLeft <= 3 && daysLeft >= 0;

                              final Color c;
                              final Color fg;
                              final IconData badgeIcon;
                              final String badgeText;

                              if (pastDue) {
                                c = AppColors.danger;
                                fg = AppColors.dangerText(isDark);
                                badgeIcon = Icons.warning_amber_rounded;
                                badgeText =
                                    '${s.dueDatePassedBanner(month.monthNum, month.dueDay)} (${s.overdueCountPill(month.unpaidCount)})';
                              } else if (daysLeft == 0) {
                                c = AppColors.amber;
                                fg = AppColors.warningText(isDark);
                                badgeIcon = Icons.timer_outlined;
                                badgeText = s.dueTodayBadge(month.dueDay);
                              } else if (daysLeft == 1) {
                                c = AppColors.amber;
                                fg = AppColors.warningText(isDark);
                                badgeIcon = Icons.timer_outlined;
                                badgeText = s.dueTomorrowBadge(month.dueDay);
                              } else if (daysLeft > 1) {
                                c = isUrgent ? AppColors.amber : AppColors.primary;
                                fg = isUrgent
                                    ? AppColors.warningText(isDark)
                                    : AppColors.primaryText(isDark);
                                badgeIcon = Icons.timer_outlined;
                                badgeText = s.dueInDaysBadge(daysLeft, month.dueDay);
                              } else {
                                c = AppColors.primary;
                                fg = AppColors.primaryText(isDark);
                                badgeIcon = Icons.event_available_rounded;
                                badgeText = s.dueDateBanner(month.monthNum, month.dueDay);
                              }

                              return Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: c.withValues(alpha: isDark ? 0.18 : 0.11),
                                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                                  border: Border.all(
                                    color: c.withValues(
                                      alpha: (pastDue || isUrgent) ? 0.48 : 0.30,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(badgeIcon, size: 13.5, color: fg),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        badgeText,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: fg,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.sharePerAptLabel,
                              style: AppTypography.label.copyWith(
                                color: AppColors.textSecondary(isDark),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                s.currency(month.sharePerApt),
                                maxLines: 1,
                                softWrap: false,
                                style: AppTypography.heroAmount.copyWith(
                                  fontSize: 32,
                                  color: AppColors.primaryText(isDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.card(isDark),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.border(isDark)),
                          ),
                          child: Text(
                            s.totalExpensesLine(
                              month.totalExpenses.toInt(),
                              month.aptsCount,
                            ),
                            style: AppTypography.caption.copyWith(
                              fontSize: 12,
                              color: AppColors.textPrimary(isDark),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Divider(height: 1, thickness: 1, color: AppColors.border(isDark)),

              // 2. Bento Middle Section: Integrated Utility Cells (or Admin Editable Grid)
              if (state.isAdminOpen)
                Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cards = <Widget>[
                        if (!month.isCoreHidden('water'))
                          ExpenseStatCard(
                            label: waterLabel,
                            value: s.currency(month.water.toInt()),
                            color: AppColors.water,
                            icon: Icons.water_drop_outlined,
                            highlighted: state.highlightedKey == 'water',
                            isEditable: true,
                            controller: waterCtrl,
                            onChanged: onFieldChanged,
                            onRename: () => _showRenameExpenseDialog(
                              context,
                              currentName: waterLabel,
                              onSave: (name) => cubit.renameCoreExpense('water', name),
                            ),
                            onDelete: () {
                              waterCtrl.text = '0';
                              cubit.removeCoreExpense('water');
                            },
                          ),
                        if (!month.isCoreHidden('elec'))
                          ExpenseStatCard(
                            label: elecLabel,
                            value: s.currency(month.elec.toInt()),
                            color: AppColors.electricity,
                            icon: Icons.bolt_outlined,
                            highlighted: state.highlightedKey == 'elec',
                            isEditable: true,
                            controller: elecCtrl,
                            onChanged: onFieldChanged,
                            onRename: () => _showRenameExpenseDialog(
                              context,
                              currentName: elecLabel,
                              onSave: (name) => cubit.renameCoreExpense('elec', name),
                            ),
                            onDelete: () {
                              elecCtrl.text = '0';
                              cubit.removeCoreExpense('elec');
                            },
                          ),
                        if (!month.isCoreHidden('elev'))
                          ExpenseStatCard(
                            label: elevLabel,
                            value: s.currency(month.elev.toInt()),
                            color: AppColors.elevator,
                            icon: Icons.elevator_outlined,
                            highlighted: state.highlightedKey == 'elev',
                            isEditable: true,
                            controller: elevCtrl,
                            onChanged: onFieldChanged,
                            onRename: () => _showRenameExpenseDialog(
                              context,
                              currentName: elevLabel,
                              onSave: (name) => cubit.renameCoreExpense('elev', name),
                            ),
                            onDelete: () {
                              elevCtrl.text = '0';
                              cubit.removeCoreExpense('elev');
                            },
                          ),
                        if (!month.isCoreHidden('clean'))
                          ExpenseStatCard(
                            label: cleanLabel,
                            value: s.currency(month.clean.toInt()),
                            color: AppColors.cleaning,
                            icon: Icons.cleaning_services_outlined,
                            highlighted: state.highlightedKey == 'clean',
                            isEditable: true,
                            controller: cleanCtrl,
                            onChanged: onFieldChanged,
                            onRename: () => _showRenameExpenseDialog(
                              context,
                              currentName: cleanLabel,
                              onSave: (name) => cubit.renameCoreExpense('clean', name),
                            ),
                            onDelete: () {
                              cleanCtrl.text = '0';
                              cubit.removeCoreExpense('clean');
                            },
                          ),
                        for (int i = 0; i < month.customExpenses.length; i++)
                          ExpenseStatCard(
                            key: ValueKey('custom_${month.id}_${month.customExpenses[i].id}'),
                            label: month.customExpenses[i].name,
                            value: s.currency(month.customExpenses[i].amount.toInt()),
                            color: _customAccentColors[i % _customAccentColors.length],
                            icon: Icons.receipt_long_outlined,
                            highlighted: false,
                            isEditable: true,
                            initialEditText: month.customExpenses[i].amount.toInt().toString(),
                            onTextChanged: (val) => cubit.updateCustomExpenseAmount(
                              month.customExpenses[i].id,
                              double.tryParse(val.trim()) ?? 0,
                            ),
                            onRename: () => _showRenameExpenseDialog(
                              context,
                              currentName: month.customExpenses[i].name,
                              onSave: (name) => cubit.renameCustomExpense(
                                month.customExpenses[i].id,
                                name,
                              ),
                            ),
                            onDelete: () => cubit.removeCustomExpense(month.customExpenses[i].id),
                          ),
                      ];

                      final perRow = constraints.maxWidth < 500 ? 2 : 4;
                      final rows = <Widget>[];
                      for (int start = 0; start < cards.length; start += perRow) {
                        final end = (start + perRow) > cards.length ? cards.length : (start + perRow);
                        final slice = cards.sublist(start, end);
                        if (rows.isNotEmpty) {
                          rows.add(const SizedBox(height: AppSpacing.xs));
                        }
                        rows.add(
                          Row(
                            children: [
                              for (int j = 0; j < slice.length; j++) ...[
                                if (j > 0) const SizedBox(width: AppSpacing.xs),
                                Expanded(child: slice[j]),
                              ],
                            ],
                          ),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...rows,
                          const SizedBox(height: AppSpacing.xs),
                          InkWell(
                            onTap: () => _showAddCustomExpenseDialog(context),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: isDark ? 0.10 : 0.06),
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 16,
                                    color: AppColors.primaryText(isDark),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    s.addCustomExpenseBtn,
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.primaryText(isDark),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                )
              else
                Column(
                  children: [
                    for (int rowStart = 0; rowStart < bentoItems.length; rowStart += 2) ...[
                      if (rowStart > 0)
                        Divider(height: 1, thickness: 1, color: AppColors.border(isDark)),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _BentoUtilityCell(
                                label: bentoItems[rowStart].label,
                                value: bentoItems[rowStart].value,
                                color: bentoItems[rowStart].color,
                                icon: bentoItems[rowStart].icon,
                                highlighted: bentoItems[rowStart].highlighted,
                                isDark: isDark,
                              ),
                            ),
                            if (rowStart + 1 < bentoItems.length) ...[
                              VerticalDivider(
                                width: 1,
                                thickness: 1,
                                color: AppColors.border(isDark),
                              ),
                              Expanded(
                                child: _BentoUtilityCell(
                                  label: bentoItems[rowStart + 1].label,
                                  value: bentoItems[rowStart + 1].value,
                                  color: bentoItems[rowStart + 1].color,
                                  icon: bentoItems[rowStart + 1].icon,
                                  highlighted: bentoItems[rowStart + 1].highlighted,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

              // 3. Bento Footer: Utility Receipts Bar (if any)
              if (hasReceiptsBar) ...[
                Divider(height: 1, thickness: 1, color: AppColors.border(isDark)),
                Container(
                  color: AppColors.surface(isDark).withValues(alpha: isDark ? 0.55 : 0.65),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: _UtilityReceiptsBar(
                    cubit: cubit,
                    state: state,
                    month: month,
                  ),
                ),
              ],
            ],
          ),
        ),

        // 4. Admin Edit Panel (Animated)
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          child: state.isAdminOpen
              ? Container(
                  margin: const EdgeInsetsDirectional.only(top: AppSpacing.md),
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.card(isDark),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border(isDark)),
                    boxShadow: AppShadows.card(isDark),
                  ),
                  child: AdminEditPanel(
                    cubit: cubit,
                    state: state,
                    aptsCtrl: aptsCtrl,
                    dueDayCtrl: dueDayCtrl,
                    onFieldChanged: onFieldChanged,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _BentoUtilityCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool highlighted;
  final bool isDark;

  const _BentoUtilityCell({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.highlighted,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      color: highlighted ? color.withValues(alpha: isDark ? 0.14 : 0.08) : null,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textSecondary(isDark),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.statAmount.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UtilityReceiptsBar extends StatelessWidget {
  final BuildingCubit cubit;
  final BuildingState state;
  final MonthBill month;

  const _UtilityReceiptsBar({
    required this.cubit,
    required this.state,
    required this.month,
  });

  Future<void> _pickAndUpload(BuildContext context, String utility) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1400,
      maxHeight: 1400,
      imageQuality: 72,
    );
    if (file == null) return;
    final rawBytes = await file.readAsBytes();
    final bytes = await compressReceiptImage(rawBytes);
    await cubit.setUtilityReceipt(utility: utility, imageBytes: bytes);
  }

  Future<void> _viewReceipt(
    BuildContext context, {
    required String utilityKey,
    required String label,
    required String? url,
    required Uint8List? localBytes,
  }) async {
    final isDark = state.isDarkMode;
    final s = state.s;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card(isDark),
        title: Text(
          s.utilityReceiptDialogTitle(label),
          style: AppTypography.headline.copyWith(fontSize: 15),
        ),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: ZoomableImageView(
              bytes: localBytes,
              imageUrl: url,
              tapToZoomLabel: s.contactTapToZoomHint,
              title: s.utilityReceiptDialogTitle(label),
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
        ),
        actions: [
          if (state.isAdminAuthenticated) ...[
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await cubit.setUtilityReceipt(utility: utilityKey, imageBytes: null);
              },
              child: Text(
                s.removeUtilityReceiptBtn,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _pickAndUpload(context, utilityKey);
              },
              child: Text(s.attachBillAfterPayBtn),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = state.isDarkMode;
    final hasWater = (month.waterReceiptUrl != null && month.waterReceiptUrl!.isNotEmpty) ||
        month.waterLocalBytes != null;
    final hasElec = (month.elecReceiptUrl != null && month.elecReceiptUrl!.isNotEmpty) ||
        month.elecLocalBytes != null;

    final showWater = hasWater || !month.isCoreHidden('water');
    final showElec = hasElec || !month.isCoreHidden('elec');

    if ((!showWater && !showElec) || (!hasWater && !hasElec && !state.isAdminAuthenticated)) {
      return const SizedBox.shrink();
    }

    final waterLabel = month.coreLabel('water', s.waterBillLabel);
    final elecLabel = month.coreLabel('elec', s.elecBillLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showWater)
          _pill(
            context: context,
            isDark: isDark,
            icon: Icons.water_drop_outlined,
            color: AppColors.water,
            label: waterLabel,
            hasReceipt: hasWater,
            onTap: hasWater
                ? () => _viewReceipt(
                      context,
                      utilityKey: 'water',
                      label: waterLabel,
                      url: month.waterReceiptUrl,
                      localBytes: month.waterLocalBytes,
                    )
                : (state.isAdminAuthenticated ? () => _pickAndUpload(context, 'water') : null),
          ),
        if (showWater && showElec) const SizedBox(height: AppSpacing.xs),
        if (showElec)
          _pill(
            context: context,
            isDark: isDark,
            icon: Icons.bolt_rounded,
            color: AppColors.electricity,
            label: elecLabel,
            hasReceipt: hasElec,
            onTap: hasElec
                ? () => _viewReceipt(
                      context,
                      utilityKey: 'elec',
                      label: elecLabel,
                      url: month.elecReceiptUrl,
                      localBytes: month.elecLocalBytes,
                    )
                : (state.isAdminAuthenticated ? () => _pickAndUpload(context, 'elec') : null),
          ),
      ],
    );
  }

  Widget _pill({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required Color color,
    required String label,
    required bool hasReceipt,
    required VoidCallback? onTap,
  }) {
    final s = state.s;
    final badgeText = hasReceipt
        ? s.viewBillReceiptBtn
        : (state.isAdminAuthenticated ? s.attachBillAfterPayBtn : s.utilityPendingBadge);
    final accent = hasReceipt ? AppColors.emeraldText(isDark) : color;

    final displayLabel =
        label.contains('فاتورة') || label.toLowerCase().contains('bill')
            ? label
            : s.utilityBillLabel(label);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface(isDark),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: hasReceipt
                  ? AppColors.emerald.withValues(alpha: 0.4)
                  : AppColors.border(isDark),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$displayLabel: $badgeText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hasReceipt
                        ? AppColors.emeraldText(isDark)
                        : AppColors.textSecondary(isDark),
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

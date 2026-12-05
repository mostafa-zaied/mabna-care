import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/apartment_avatar.dart';
import '../../cubit/building_cubit.dart';
import '../../cubit/building_state.dart';
import '../../models/building_models.dart';

const String _kAppUrl = 'https://mabna-care.web.app/';
const String _kInstaPayPhone = '01021950445';

String _normalizeEgyptWhatsAppPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  if (digits.startsWith('00')) return digits.substring(2);
  if (digits.startsWith('20')) return digits;
  if (digits.startsWith('0')) return '2$digits';
  return digits;
}

String _buildPersonalMessage({
  required BuildingState state,
  required MonthBill month,
  required int aptNum,
  required int totalDue,
}) {
  final name = state.aptLabel(aptNum);
  final isEn = state.localeCode == 'en';
  if (isEn) {
    final dueLine = month.hasDueDate
        ? ' (due by day ${month.dueDay})'
        : '';
    return 'Hello $name 🌷\n'
        'Gentle reminder for Month ${month.monthNum} building expenses$dueLine:\n'
        '• Amount due: $totalDue EGP\n'
        '• InstaPay: $_kInstaPayPhone\n\n'
        'You can upload your receipt or mark Paid in Cash via MABNA CARE:\n'
        '$_kAppUrl\n'
        'Thank you!';
  }
  final dueLine = month.hasDueDate
      ? ' (آخر موعد يوم ${month.dueDay})'
      : '';
  return 'السلام عليكم $name 🌷\n'
      'تذكير لطيف بمصاريف العمارة لشهر ${month.monthNum}$dueLine:\n'
      '• المبلغ المستحق: $totalDue ج.م\n'
      '• التحويل عبر InstaPay: $_kInstaPayPhone\n\n'
      'يمكنك رفع صورة الإيصال أو اختيار «تم الدفع كاش» من تطبيق MABNA CARE:\n'
      '$_kAppUrl\n'
      'شكراً لتعاونكم الدائم 🤍';
}

String _buildGroupMessage({
  required BuildingState state,
  required MonthBill month,
  required List<({int aptNum, int due})> unpaidList,
}) {
  final isEn = state.localeCode == 'en';
  final lines = unpaidList
      .map((u) => '• ${state.aptLabel(u.aptNum)}: ${u.due} ${isEn ? 'EGP' : 'ج.م'}')
      .join('\n');

  if (isEn) {
    final dueLine = month.hasDueDate
        ? '\n🗓️ Due by day ${month.dueDay}'
        : '';
    return '🏢 *MABNA CARE — Month ${month.monthNum} Reminder*$dueLine\n\n'
        'Gentle reminder for the remaining apartments:\n'
        '$lines\n\n'
        '💳 InstaPay: $_kInstaPayPhone\n'
        '🔗 Confirm payment (receipt or cash):\n$_kAppUrl\n'
        'Thank you all!';
  }
  final dueLine = month.hasDueDate
      ? '\n🗓️ آخر موعد للسداد يوم ${month.dueDay}'
      : '';
  return '🏢 *تذكير بمصاريف العمارة — شهر ${month.monthNum}*$dueLine\n\n'
      'تذكير لطيف للسكان المتبقيين لسداد مصاريف الشهر:\n'
      '$lines\n\n'
      '💳 التحويل عبر InstaPay: $_kInstaPayPhone\n'
      '🔗 لتأكيد الدفع (إيصال أو كاش) من التطبيق:\n$_kAppUrl\n'
      'شكراً لتعاونكم جميعاً 🤍';
}

Future<void> _openWhatsApp({String? phone, required String text}) async {
  final normalized = phone == null ? '' : _normalizeEgyptWhatsAppPhone(phone);
  final encoded = Uri.encodeComponent(text);
  final uri = Uri.parse(
    normalized.isNotEmpty
        ? 'https://wa.me/$normalized?text=$encoded'
        : 'https://wa.me/?text=$encoded',
  );
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Future<void> showSmartReminderDialog({
  required BuildContext context,
  required BuildingCubit cubit,
  required BuildingState state,
  required MonthBill month,
  required List<int> unpaidAptNums,
}) async {
  if (unpaidAptNums.isEmpty) return;

  final s = state.s;
  final isDark = state.isDarkMode;

  final unpaidItems = unpaidAptNums.map((aptNum) {
    final specialDue = state.specialAptFees
        .where((f) => f.aptNum == aptNum && !f.isPaid)
        .fold<double>(0, (sum, f) => sum + f.amount)
        .round();
    final due = month.dueFor(aptNum) + specialDue;
    return (aptNum: aptNum, due: due);
  }).toList();

  final totalRemaining = unpaidItems.fold<int>(0, (sum, u) => sum + u.due);
  final groupMsg = _buildGroupMessage(
    state: state,
    month: month,
    unpaidList: unpaidItems,
  );

  bool sendingPush = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xl,
        ),
        backgroundColor: AppColors.card(isDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: AppColors.border(isDark)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.deepNavy, AppColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.smartReminderTitle,
                            style: AppTypography.headline.copyWith(
                              fontSize: 16,
                              color: AppColors.textPrimary(isDark),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.smartReminderSubtitle(
                              unpaidItems.length,
                              month.monthNum,
                              totalRemaining,
                            ),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary(isDark),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // Quick Bulk Actions: Group WhatsApp + Copy + Push Unpaid
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: ElevatedButton.icon(
                        onPressed: () => _openWhatsApp(text: groupMsg),
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: Text(
                          s.smartReminderSendGroupWa,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: groupMsg));
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(s.smartReminderCopiedToast),
                                backgroundColor: AppColors.emerald,
                              ),
                            );
                          }
                        },
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 15,
                          color: AppColors.primaryText(isDark),
                        ),
                        label: Text(
                          s.smartReminderCopyGroup,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.primaryText(isDark),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          side: BorderSide(color: AppColors.border(isDark)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xs),

                OutlinedButton.icon(
                  onPressed: sendingPush
                      ? null
                      : () async {
                          setModalState(() => sendingPush = true);
                          final ok = await cubit.sendManualPushNotification(
                            title: s.smartReminderPushTitle(month.monthNum),
                            body: s.smartReminderPushBody(month.monthNum),
                            audience: 'apartments',
                            targetAptNums: unpaidAptNums,
                          );
                          if (ctx.mounted) {
                            setModalState(() => sendingPush = false);
                            if (ok) Navigator.pop(ctx);
                          }
                        },
                  icon: sendingPush
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryText(isDark),
                          ),
                        )
                      : Icon(
                          Icons.send_rounded,
                          size: 15,
                          color: AppColors.primaryText(isDark),
                        ),
                  label: Text(
                    s.smartReminderSendPush,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primaryText(isDark),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor:
                        AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.07),
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),
                Divider(height: 1, color: AppColors.border(isDark)),
                const SizedBox(height: AppSpacing.sm),

                // Per-Apartment Direct WhatsApp List
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: unpaidItems.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.xs + 2),
                    itemBuilder: (_, idx) {
                      final item = unpaidItems[idx];
                      final profile = state.apartmentProfiles[item.aptNum];
                      final phone = profile?.phone.trim() ?? '';
                      final personalMsg = _buildPersonalMessage(
                        state: state,
                        month: month,
                        aptNum: item.aptNum,
                        totalDue: item.due,
                      );

                      return Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface(isDark),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border(isDark)),
                        ),
                        child: Row(
                          children: [
                            ApartmentAvatar(
                              aptNum: item.aptNum,
                              avatarUrl: (profile != null && profile.hasAvatar)
                                  ? profile.avatarUrl
                                  : null,
                              size: 32,
                              borderRadius: 99,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.aptLabel(item.aptNum),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.textPrimary(isDark),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    s.currency(item.due),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.warningText(isDark),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: s.smartReminderCopyGroup,
                              visualDensity: VisualDensity.compact,
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: personalMsg),
                                );
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(s.smartReminderCopiedToast),
                                      backgroundColor: AppColors.emerald,
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                Icons.copy_outlined,
                                size: 17,
                                color: AppColors.textSecondary(isDark),
                              ),
                            ),
                            const SizedBox(width: 2),
                            ElevatedButton.icon(
                              onPressed: () => _openWhatsApp(
                                phone: phone.isNotEmpty ? phone : null,
                                text: personalMsg,
                              ),
                              icon: const Icon(Icons.chat_rounded, size: 14),
                              label: Text(
                                s.smartReminderWaDirectBtn,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.emerald,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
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
            ),
          ),
        ),
      ),
    ),
  );
}

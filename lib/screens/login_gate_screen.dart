import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../cubit/building_cubit.dart';
import '../cubit/building_state.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/dialogs/admin_login_dialog.dart';
import '../widgets/seasonal/winter_village_widgets.dart';

class LoginGateScreen extends StatefulWidget {
  const LoginGateScreen({super.key});

  @override
  State<LoginGateScreen> createState() => _LoginGateScreenState();
}

class _LoginGateScreenState extends State<LoginGateScreen> {
  final _codeCtrl = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildingCubit cubit, BuildingState state) async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _error = state.s.errWrongBuildingCode);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final err = await cubit.unlockBuildingWithCode(code);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _submitting = false;
        _error = err;
      });
      return;
    }
    setState(() => _submitting = false);
  }

  Future<void> _openWhatsAppManager(BuildingState state) async {
    final msg = state.localeCode == 'en'
        ? 'Hello, please share the building access code for MABNA CARE.'
        : 'السلام عليكم، ممكن كود دخول العمارة على تطبيق MABNA CARE؟';
    final uri = Uri.parse(
      'https://wa.me/201021950445?text=${Uri.encodeComponent(msg)}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BuildingCubit, BuildingState>(
      builder: (context, state) {
        final cubit = context.read<BuildingCubit>();
        final s = state.s;
        final isDark = state.isDarkMode;

        return Scaffold(
          backgroundColor: AppColors.bgTop(isDark),
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.bgTop(isDark), AppColors.bg(isDark)],
                    stops: const [0.0, 0.45],
                  ),
                ),
              ),
              Positioned.fill(
                child: SnowfallOverlay(isDark: isDark, flakeCount: 50),
              ),
              SafeArea(
              child: Column(
                children: [
                  ChristmasLightsGarland(isDark: isDark, height: 16),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => cubit.setLocale(
                            state.localeCode == 'ar' ? 'en' : 'ar',
                          ),
                          icon: const Icon(Icons.language_rounded, size: 17),
                          label: Text(
                            state.localeCode == 'ar' ? 'EN' : 'عربي',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: s.drawerThemeLabel,
                          onPressed: cubit.toggleTheme,
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            color: AppColors.textPrimary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: AppCard(
                            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.primary, AppColors.burgundy],
                                        begin: AlignmentDirectional.topStart,
                                        end: AlignmentDirectional.bottomEnd,
                                      ),
                                      borderRadius: BorderRadius.circular(AppRadius.xl),
                                      border: Border.all(
                                        color: AppColors.champagneGoldLight.withValues(alpha: 0.65),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary.withValues(alpha: 0.32),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.apartment_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  s.appTitle,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.headline.copyWith(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary(isDark),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s.loginGateSubtitle,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary(isDark),
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                TextField(
                                  controller: _codeCtrl,
                                  obscureText: _obscure,
                                  enabled: !_submitting,
                                  onSubmitted: (_) => _submit(cubit, state),
                                  decoration: InputDecoration(
                                    labelText: s.buildingCodeLabel,
                                    hintText: s.buildingCodeHint,
                                    prefixIcon: const Icon(
                                      Icons.vpn_key_outlined,
                                      size: 19,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscure = !_obscure,
                                      ),
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),

                                if (_error != null) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.dangerText(isDark),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],

                                const SizedBox(height: AppSpacing.lg),

                                AppPrimaryButton(
                                  label: s.loginGateEnterBtn,
                                  icon: Icons.login_rounded,
                                  loading: _submitting,
                                  onPressed: _submitting
                                      ? null
                                      : () => _submit(cubit, state),
                                ),

                                const SizedBox(height: AppSpacing.xs),
                                TextButton.icon(
                                  onPressed: () => _openWhatsAppManager(state),
                                  icon: Icon(
                                    Icons.chat_rounded,
                                    size: 15,
                                    color: AppColors.emeraldText(isDark),
                                  ),
                                  label: Text(
                                    s.whatsappManagerBtn,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.emeraldText(isDark),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: AppSpacing.md),
                                Divider(height: 1, color: AppColors.border(isDark)),
                                const SizedBox(height: AppSpacing.md),

                                OutlinedButton.icon(
                                  onPressed: _submitting
                                      ? null
                                      : () => showAdminLoginDialog(
                                            context,
                                            s,
                                            onVerifyPassword: (pass) =>
                                                cubit.openAdmin(
                                              pass,
                                              showErrorToast: false,
                                            ),
                                          ),
                                  icon: const Icon(
                                    Icons.admin_panel_settings_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    s.loginGateAdminBtn,
                                    style: AppTypography.label.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    side: BorderSide(
                                      color: AppColors.border(isDark),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/auth_page_header.dart';
import '../../profile/presentation/support_screen.dart';
import '../domain/otp_args.dart';
import 'forgot_password_screen.dart';

/// Écran de connexion (maquette Stitch : « Connexion »).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _smsMode = false;
  bool _obscurePassword = true;

  /// Tentatives invalides consécutives avant verrouillage temporaire
  /// (maquette Stitch « Connexion — Trop de tentatives »).
  int _attempts = 0;
  int _lockSecondsLeft = 0;
  Timer? _lockTimer;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _lockTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String get _lockLabel {
    final minutes = (_lockSecondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_lockSecondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _startLockout() {
    setState(() => _lockSecondsLeft = 300);
    _lockTimer?.cancel();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockSecondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _lockSecondsLeft = 0;
          _attempts = 0;
        });
      } else {
        setState(() => _lockSecondsLeft--);
      }
    });
  }

  void _submit() {
    if (_lockSecondsLeft > 0) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      _attempts++;
      if (_attempts >= 3) _startLockout();
      return;
    }
    _attempts = 0;

    if (_smsMode) {
      analytics.track('login', {'method': 'otp'});
      context.push(
        AppRoutes.otp,
        extra: OtpArgs(
          phoneNumber: _phoneController.text.trim(),
          isSignup: false,
        ),
      );
    } else {
      analytics.track('login', {'method': 'email'});
      // Branchement Supabase Auth prévu : connexion e-mail / mot de passe.
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthPageHeader(
                title: 'Bon retour sur MI CASA',
                onBack: () => popOrGo(context, AppRoutes.welcome),
                subtitle: Text(
                  'Connectez-vous pour retrouver vos annonces favorites et vos '
                  'échanges.',
                  style: AppTypography.bodyMd.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ModeTabs(
                smsMode: _smsMode,
                onChanged: (sms) => setState(() => _smsMode = sms),
              ),
              const SizedBox(height: AppSpacing.md),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_smsMode) ...[
                      _FieldLabel(label: 'Numéro de téléphone'),
                      const SizedBox(height: AppSpacing.xs),
                      TextFormField(
                        key: const ValueKey('login_phone'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        decoration: const InputDecoration(
                          hintText: '+241 06 00 00 00',
                        ),
                        validator: (value) =>
                            (value == null || value.trim().length < 6)
                            ? 'Saisissez votre numéro'
                            : null,
                      ),
                    ] else ...[
                      _FieldLabel(label: 'Adresse e-mail'),
                      const SizedBox(height: AppSpacing.xs),
                      TextFormField(
                        key: const ValueKey('login_email'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          hintText: 'marc.kouassi@exemple.ga',
                        ),
                        validator: (value) =>
                            (value == null || !value.contains('@'))
                            ? 'Adresse e-mail invalide'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _FieldLabel(label: 'Mot de passe'),
                      const SizedBox(height: AppSpacing.xs),
                      TextFormField(
                        key: const ValueKey('login_password'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: 'Votre mot de passe',
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Afficher le mot de passe'
                                : 'Masquer le mot de passe',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: (value) =>
                            (value == null || value.length < 6)
                            ? '6 caractères minimum'
                            : null,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: const ValueKey('login_forgot_password'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Mot de passe oublié ?',
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    if (_lockSecondsLeft > 0) ...[
                      Container(
                        key: const ValueKey('login_locked_banner'),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.accentGoldSoft,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Icon(
                                Icons.lock_clock_outlined,
                                size: 20,
                                color: AppColors.onAccentGold,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Trop de tentatives',
                                    style: AppTypography.labelLg.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Par mesure de sécurité, la connexion '
                                    'est temporairement bloquée. Veuillez '
                                    'patienter avant de réessayer.',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              _lockLabel,
                              key: const ValueKey('login_lock_timer'),
                              style: AppTypography.labelLg.copyWith(
                                color: scheme.onSurface,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Center(
                        child: TextButton.icon(
                          key: const ValueKey('login_lock_support'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SupportScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.support_agent, size: 18),
                          label: const Text('Contacter le support'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    PrimaryButton(
                      key: const ValueKey('login_submit'),
                      label: _smsMode ? 'Recevoir un code' : 'Se connecter',
                      onPressed: _lockSecondsLeft > 0 ? null : _submit,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Nouveau sur MI CASA ?',
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('login_create_account'),
                    onPressed: () => context.push(AppRoutes.profileChoice),
                    child: Text(
                      'Créer un compte',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.smsMode, required this.onChanged});

  final bool smsMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget tab({
      required String label,
      required bool selected,
      required VoidCallback onTap,
      required Key key,
    }) {
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: InkWell(
            key: key,
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm,
                horizontal: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: selected ? AppColors.surfaceWhite : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTypography.labelMd.copyWith(
                  color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          tab(
            key: const ValueKey('login_tab_email'),
            label: 'E-mail',
            selected: !smsMode,
            onTap: () => onChanged(false),
          ),
          tab(
            key: const ValueKey('login_tab_sms'),
            label: 'Connexion par code SMS',
            selected: smsMode,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.labelMd.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

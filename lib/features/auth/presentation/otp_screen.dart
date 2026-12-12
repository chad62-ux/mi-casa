import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/auth_page_header.dart';
import 'new_password_screen.dart';

/// Vérification OTP (maquette Stitch : « Vérification OTP »).
class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    this.phoneNumber = defaultPhone,
    this.isSignup = true,
    this.isReset = false,
    this.role,
  });

  static const defaultPhone = '+241 077 12 34 56';

  final String phoneNumber;

  /// Une inscription mène à la configuration du profil, une connexion
  /// existante mène directement à l'accueil.
  final bool isSignup;

  /// Réinitialisation de mot de passe : mène au nouveau mot de passe.
  final bool isReset;

  /// Rôle choisi à l'inscription, transmis à la configuration du profil.
  final String? role;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _codeLength = 6;

  /// Code volontairement refusé en démonstration pour montrer l'erreur
  /// « Code incorrect ou expiré » (maquette Stitch). Tout autre code
  /// à 6 chiffres est accepté, comme avant.
  static const _demoWrongCode = '000000';

  final _controllers = List.generate(
    _codeLength,
    (_) => TextEditingController(),
  );
  final _focusNodes = List.generate(_codeLength, (_) => FocusNode());

  Timer? _countdownTimer;
  int _secondsLeft = 60;
  bool _isVerifying = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNodes.first.requestFocus(),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    setState(() => _secondsLeft = 60);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) _secondsLeft--;
      });
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _setBox(int index, String digit) {
    _controllers[index].value = TextEditingValue(
      text: digit,
      selection: const TextSelection.collapsed(offset: 1),
    );
  }

  /// Gère la saisie chiffre par chiffre et le collage d'un code complet.
  void _onBoxChanged(int index, String rawValue) {
    if (_hasError) setState(() => _hasError = false);
    final digits = rawValue.replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) {
      _controllers[index].clear();
      setState(() {});
      if (index > 0) _focusNodes[index - 1].requestFocus();
      return;
    }

    if (digits.length == 1) {
      _setBox(index, digits);
      setState(() {});
      if (index < _codeLength - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    } else {
      // Collage : répartit les chiffres à partir de la case courante.
      var cursor = index;
      for (var i = 0; i < digits.length && cursor < _codeLength; i++) {
        _setBox(cursor, digits[i]);
        cursor++;
      }
      setState(() {});
      _focusNodes[cursor < _codeLength ? cursor : _codeLength - 1]
          .requestFocus();
    }

    if (_code.length == _codeLength && !_isVerifying) {
      _verify();
    }
  }

  void _verify() {
    if (_code.length != _codeLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez les 6 chiffres du code')),
      );
      return;
    }

    if (_code == _demoWrongCode) {
      setState(() => _hasError = true);
      return;
    }

    analytics.track(widget.isSignup ? 'sign_up' : 'login', {'method': 'otp'});
    _isVerifying = true;
    // La vérification réelle sera branchée sur Supabase Auth.
    if (widget.isReset) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const NewPasswordScreen()),
      );
    } else if (widget.isSignup) {
      context.go(
        AppRoutes.profileSetup,
        extra: {'phone': widget.phoneNumber, 'role': widget.role},
      );
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AuthPageHeader(
                      title: 'Vérifiez votre numéro',
                      onBack: () => popOrGo(context, AppRoutes.signup),
                      subtitle: Text.rich(
                        TextSpan(
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'Saisissez le code à 6 chiffres envoyé '
                                  'par SMS au ',
                            ),
                            TextSpan(
                              text: widget.phoneNumber,
                              style: AppTypography.labelMd.copyWith(
                                color: scheme.onSurface,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      onPressed: () => popOrGo(context, AppRoutes.signup),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Changer de numéro',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        for (var i = 0; i < _codeLength; i++) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _OtpBox(
                              index: i,
                              controller: _controllers[i],
                              focusNode: _focusNodes[i],
                              onChanged: (v) => _onBoxChanged(i, v),
                              hasError: _hasError,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (_hasError) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        key: const ValueKey('otp_error'),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: scheme.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 20,
                              color: scheme.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Code incorrect ou expiré',
                                    style: AppTypography.labelMd.copyWith(
                                      color: scheme.onErrorContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Vérifiez les 6 chiffres ou demandez un '
                                    'nouveau code par SMS.',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: scheme.onErrorContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: _secondsLeft > 0
                          ? Text.rich(
                              TextSpan(
                                style: AppTypography.bodyMd.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Renvoyer le code dans ',
                                  ),
                                  TextSpan(
                                    text: '$_secondsLeft s',
                                    style: AppTypography.labelMd.copyWith(
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : TextButton(
                              onPressed: _startCountdown,
                              child: Text(
                                'Renvoyer le code',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                    ),
                    const Spacer(),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      key: const ValueKey('otp_verify'),
                      label: 'Vérifier',
                      onPressed: _verify,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.index,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.hasError = false,
  });

  final int index;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasValue = controller.text.isNotEmpty;

    return Semantics(
      label: 'Chiffre ${index + 1}',
      textField: true,
      child: SizedBox(
        height: 56,
        child: TextField(
          key: ValueKey('otp_box_$index'),
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: AppTypography.headlineMd.copyWith(
            color: scheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '•',
            hintStyle: AppTypography.headlineMd.copyWith(color: scheme.outline),
            contentPadding: EdgeInsets.zero,
            filled: true,
            fillColor: AppColors.surfaceWhite,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide(
                color: hasError
                    ? scheme.error
                    : hasValue
                    ? scheme.primary
                    : scheme.outlineVariant,
                width: hasValue || hasError ? 2 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide(
                color: hasError ? scheme.error : scheme.primary,
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

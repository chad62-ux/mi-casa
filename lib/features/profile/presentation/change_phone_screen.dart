import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

/// Changement de numéro de téléphone (maquette Stitch :
/// « Changer de numéro »).
///
/// Démonstration : l'envoi du SMS et la validation du code sont simulés.
class ChangePhoneScreen extends StatefulWidget {
  const ChangePhoneScreen({super.key, this.currentPhone = '+241 077 45 12 89'});

  final String currentPhone;

  @override
  State<ChangePhoneScreen> createState() => _ChangePhoneScreenState();
}

class _ChangePhoneScreenState extends State<ChangePhoneScreen> {
  final _phoneController = TextEditingController(text: '066 12 84 31');
  final _codeController = TextEditingController();

  Timer? _timer;
  int _step = 0; // 0 = saisie, 1 = code, 2 = succès
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String get _cleanPhone {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('241') ? digits.substring(3) : digits;
    if (local.length != 9) return '+241 $local';
    final grouped =
        '${local.substring(0, 3)} ${local.substring(3, 5)} '
        '${local.substring(5, 7)} ${local.substring(7)}';
    return '+241 $grouped';
  }

  void _sendCode() {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('241') ? digits.substring(3) : digits;
    if (local.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez un numéro gabonais valide')),
      );
      return;
    }

    setState(() {
      _step = 1;
      _secondsLeft = 42;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Code SMS envoyé au $_cleanPhone')));
  }

  void _validateCode() {
    if (_codeController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez le code à 6 chiffres')),
      );
      return;
    }
    if (_codeController.text == '000000') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Code incorrect — vérifiez le SMS reçu')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    _timer?.cancel();
    setState(() => _step = 2);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Changer de numéro',
            backKey: ValueKey('change_phone_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: switch (_step) {
                  0 => _buildPhoneStep(scheme),
                  1 => _buildCodeStep(scheme),
                  _ => _buildSuccessStep(scheme),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneStep(ColorScheme scheme) {
    return Column(
      key: const ValueKey('change_phone_step_phone'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Numéro actuel',
                style: AppTypography.labelSm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Icon(Icons.smartphone, size: 20, color: scheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.currentPhone,
                      style: AppTypography.titleMd.copyWith(
                        color: scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified,
                          size: 14,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Vérifié',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Nouveau numéro (+241)',
          style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const ValueKey('change_phone_new'),
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d\s]')),
          ],
          decoration: const InputDecoration(
            prefixText: '+241 ',
            hintText: '077 12 34 56',
            prefixIcon: Icon(Icons.smartphone),
          ),
          style: AppTypography.bodyMd.copyWith(
            color: scheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Un code SMS à 6 chiffres sera envoyé à ce numéro gabonais.',
          style: AppTypography.labelSm.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          key: const ValueKey('change_phone_send'),
          onPressed: _sendCode,
          icon: const Icon(Icons.sms_outlined, size: 18),
          label: const Text('Recevoir le code'),
        ),
      ],
    );
  }

  Widget _buildCodeStep(ColorScheme scheme) {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Column(
      key: const ValueKey('change_phone_step_code'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.sms_outlined, size: 20, color: scheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'Code de vérification\n',
                  style: AppTypography.labelLg.copyWith(
                    color: scheme.onSurface,
                  ),
                  children: [
                    TextSpan(
                      text: 'Envoyé au $_cleanPhone',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              '$minutes:$seconds',
              style: AppTypography.labelMd.copyWith(
                color: _secondsLeft > 0
                    ? scheme.onSurfaceVariant
                    : scheme.error,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const ValueKey('change_phone_code'),
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          autofocus: true,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            counterText: '',
            hintText: '••••••',
          ),
          style: AppTypography.headlineMd.copyWith(
            color: scheme.onSurface,
            letterSpacing: 8,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          key: const ValueKey('change_phone_validate'),
          onPressed: _validateCode,
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Valider le code'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          key: const ValueKey('change_phone_resend'),
          onPressed: _secondsLeft == 0 ? _sendCode : null,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Renvoyer le code'),
        ),
      ],
    );
  }

  Widget _buildSuccessStep(ColorScheme scheme) {
    return Column(
      key: const ValueKey('change_phone_step_success'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Icon(
              Icons.check_circle,
              size: 34,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Numéro mis à jour',
          textAlign: TextAlign.center,
          style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Votre nouveau numéro',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurfaceVariant),
        ),
        Text(
          _cleanPhone,
          textAlign: TextAlign.center,
          style: AppTypography.titleMd.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'est prêt à être utilisé pour la connexion et vos alertes SMS.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          key: const ValueKey('change_phone_done'),
          onPressed: () => Navigator.of(context).pop(_cleanPhone),
          child: const Text('Terminer'),
        ),
      ],
    );
  }
}

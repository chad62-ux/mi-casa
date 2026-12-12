import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

/// Vérification de l'adresse e-mail (maquette Stitch :
/// « Vérification de l'e-mail »).
///
/// Démonstration : l'envoi du lien est simulé et un compte à rebours de 45 s
/// régule le renvoi. Aucun e-mail réel n'est expédié.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    super.key,
    this.initialEmail = 'nadia.obiang@estuaire.ga',
  });

  final String initialEmail;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  late final TextEditingController _emailController;
  Timer? _timer;
  bool _sent = false;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _sendLink({bool resend = false}) {
    final email = _emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez une adresse e-mail valide')),
      );
      return;
    }

    setState(() {
      _sent = true;
      _secondsLeft = 45;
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resend
              ? 'Nouveau lien envoyé à $email'
              : 'Lien de vérification envoyé à $email',
        ),
      ),
    );
  }

  void _editEmail() {
    _timer?.cancel();
    setState(() {
      _sent = false;
      _secondsLeft = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final email = _emailController.text.trim();

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Vérification e-mail',
            backKey: ValueKey('email_verify_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.accentGoldSoft,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Icon(
                        Icons.mark_email_unread_outlined,
                        size: 30,
                        color: AppColors.onAccentGold,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Confirmez votre adresse e-mail',
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Saisissez votre adresse e-mail pour recevoir un lien de '
                    'confirmation sécurisé et recevoir vos reçus MI CASA.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    key: const ValueKey('email_verify_email'),
                    controller: _emailController,
                    enabled: !_sent,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Adresse e-mail',
                      hintText: 'vous@exemple.ga',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    style: AppTypography.bodyMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (!_sent)
                    FilledButton.icon(
                      key: const ValueKey('email_verify_send'),
                      onPressed: _sendLink,
                      icon: const Icon(Icons.send, size: 18),
                      label: const Text('Envoyer le lien de vérification'),
                    )
                  else ...[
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
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 20,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Lien de vérification envoyé',
                                  style: AppTypography.labelLg.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text.rich(
                            TextSpan(
                              text: 'Consultez la boîte de réception de ',
                              children: [
                                TextSpan(
                                  text: email,
                                  style: AppTypography.labelMd.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const TextSpan(text: '.'),
                              ],
                            ),
                            style: AppTypography.bodyMd.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                _secondsLeft > 0
                                    ? 'Renvoyer dans '
                                          '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}'
                                          ':'
                                          '${(_secondsLeft % 60).toString().padLeft(2, '0')}'
                                    : 'Vous pouvez demander un nouveau lien',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton.icon(
                      key: const ValueKey('email_verify_resend'),
                      onPressed: _secondsLeft == 0
                          ? () => _sendLink(resend: true)
                          : null,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Renvoyer le lien'),
                    ),
                    TextButton(
                      key: const ValueKey('email_verify_edit'),
                      onPressed: _editEmail,
                      child: const Text('Modifier l’adresse'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Vous ne trouvez pas l’e-mail ? Vérifiez vos '
                          'courriers indésirables (spam).',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

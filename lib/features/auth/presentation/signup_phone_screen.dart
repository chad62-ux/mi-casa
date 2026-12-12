import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/auth_page_header.dart';
import '../../profile/presentation/legal_info_screen.dart';
import '../domain/otp_args.dart';

/// Inscription par téléphone (maquette Stitch : « Inscription par téléphone »).
class SignupPhoneScreen extends StatefulWidget {
  const SignupPhoneScreen({super.key, this.role});

  /// Rôle choisi sur l'écran de choix du profil (client/agent/agency).
  final String? role;

  @override
  State<SignupPhoneScreen> createState() => _SignupPhoneScreenState();
}

class _SignupPhoneScreenState extends State<SignupPhoneScreen> {
  static const _countryCodes = [
    ('GA', '+241', '077 12 34 56'),
    ('CM', '+237', '6 71 23 45 67'),
    ('CG', '+242', '06 123 45 67'),
    ('CI', '+225', '07 12 34 56 78'),
    ('FR', '+33', '6 12 34 56 78'),
  ];

  String _countryCode = '+241';
  String _phoneHint = '077 12 34 56';
  bool _acceptedTerms = false;

  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez accepter les CGU et la confidentialité'),
        ),
      );
      return;
    }

    final phone = '$_countryCode ${_phoneController.text.trim()}';
    context.push(
      AppRoutes.otp,
      extra: OtpArgs(phoneNumber: phone, isSignup: true, role: widget.role),
    );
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
                title: 'Votre numéro de téléphone',
                onBack: () => popOrGo(context, AppRoutes.profileChoice),
                subtitle: Text(
                  'Nous vous enverrons un code de vérification par SMS pour '
                  'sécuriser votre compte.',
                  style: AppTypography.bodyMd.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Numéro de téléphone',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CountryCodeDropdown(
                          countryCodes: _countryCodes,
                          value: _countryCode,
                          onChanged: (code, hint) => setState(() {
                            _countryCode = code;
                            _phoneHint = hint;
                          }),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextFormField(
                            key: const ValueKey('signup_phone'),
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9 ]'),
                              ),
                            ],
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            decoration: InputDecoration(hintText: _phoneHint),
                            validator: (value) {
                              final digits = (value ?? '').replaceAll(' ', '');
                              if (digits.length < 6) {
                                return 'Numéro invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Indicatif Gabon (+241) prérempli · ex. 077 12 34 56',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ConsentCard(
                      accepted: _acceptedTerms,
                      onChanged: (v) => setState(() => _acceptedTerms = v),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Cochez cette case pour accepter les CGU et '
                            'activer l’envoi du code SMS.',
                            key: const ValueKey('signup_consent_hint'),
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
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                key: const ValueKey('signup_submit'),
                label: 'Recevoir le code',
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.login),
                  child: Text(
                    'Utiliser mon e-mail à la place',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.primary,
                    ),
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

class _CountryCodeDropdown extends StatelessWidget {
  const _CountryCodeDropdown({
    required this.countryCodes,
    required this.value,
    required this.onChanged,
  });

  final List<(String, String, String)> countryCodes;
  final String value;
  final void Function(String code, String hint) onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: Icon(Icons.expand_more, color: scheme.onSurfaceVariant),
          style: AppTypography.bodyMd.copyWith(
            color: scheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          items: [
            for (final (country, code, _) in countryCodes)
              DropdownMenuItem(value: code, child: Text('$country $code')),
          ],
          onChanged: (code) {
            if (code == null) return;
            final hint = countryCodes
                .firstWhere((entry) => entry.$2 == code)
                .$3;
            onChanged(code, hint);
          },
        ),
      ),
    );
  }
}

class _ConsentCard extends StatelessWidget {
  const _ConsentCard({required this.accepted, required this.onChanged});

  final bool accepted;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final linkStyle = AppTypography.labelSm.copyWith(
      color: scheme.primary,
      decoration: TextDecoration.underline,
    );

    void pushLegal(int tab) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LegalInfoScreen(initialTab: tab),
        ),
      );
    }

    return InkWell(
      key: const ValueKey('signup_consent'),
      onTap: () => onChanged(!accepted),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IgnorePointer(
              child: Checkbox(
                value: accepted,
                onChanged: (_) {},
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  children: [
                    const TextSpan(text: 'J’accepte les '),
                    TextSpan(
                      text: 'Conditions Générales d’Utilisation (CGU)',
                      style: linkStyle,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => pushLegal(0),
                    ),
                    const TextSpan(text: ' et la '),
                    TextSpan(
                      text: 'Politique de confidentialité',
                      style: linkStyle,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => pushLegal(1),
                    ),
                    const TextSpan(text: ' de MI CASA.'),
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

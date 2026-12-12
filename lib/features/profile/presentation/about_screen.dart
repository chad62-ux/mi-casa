import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_logo.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import 'legal_info_screen.dart';
import 'licenses_screen.dart';
import 'profile_widgets.dart';

/// À propos (maquette Stitch : « À propos »).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _pushLegal(BuildContext context, int tab) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LegalInfoScreen(initialTab: tab)),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'À propos',
            backKey: ValueKey('about_back'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.xl,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.deepGreen,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: AppLogo(size: 32, color: AppColors.accentGold),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'MI CASA',
                        style: AppTypography.headlineMd.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'v1.0.0',
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'L’immobilier gabonais, simple et de confiance.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _aboutRow(
                          context,
                          key: const ValueKey('about_contact'),
                          icon: Icons.mail_outline,
                          label: 'Nous contacter',
                          onTap: () async {
                            try {
                              final ok = await launchUrl(
                                Uri.parse(
                                  'mailto:contact@micasa.ga'
                                  '?subject=MI%20CASA%20—%20Contact',
                                ),
                              );
                              if (!ok) throw Exception();
                            } catch (_) {
                              if (!context.mounted) return;
                              _showMessage(
                                context,
                                'Écrivez-nous à contact@micasa.ga',
                              );
                            }
                          },
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _aboutRow(
                          context,
                          key: const ValueKey('about_onboarding'),
                          icon: Icons.play_circle_outline,
                          label: 'Revoir l’onboarding',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const OnboardingScreen(review: true),
                              ),
                            );
                          },
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _aboutRow(
                          context,
                          key: const ValueKey('about_licenses'),
                          icon: Icons.code,
                          label: 'Licences open-source',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LicensesScreen(),
                              ),
                            );
                          },
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _aboutRow(
                          context,
                          key: const ValueKey('about_terms'),
                          icon: Icons.description_outlined,
                          label: 'Conditions d’utilisation',
                          onTap: () => _pushLegal(context, 0),
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _aboutRow(
                          context,
                          key: const ValueKey('about_privacy'),
                          icon: Icons.privacy_tip_outlined,
                          label: 'Confidentialité',
                          onTap: () => _pushLegal(context, 1),
                        ),
                        Divider(height: 1, color: scheme.outlineVariant),
                        _aboutRow(
                          context,
                          key: const ValueKey('about_legal'),
                          icon: Icons.gavel,
                          label: 'Mentions légales',
                          onTap: () => _pushLegal(context, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.md,
            ),
            child: Text(
              '© 2026 MI CASA Gabon',
              textAlign: TextAlign.center,
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(
    BuildContext context, {
    Key? key,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      key: key,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

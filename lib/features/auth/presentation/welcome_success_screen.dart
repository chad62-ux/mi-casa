import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/user_profile.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_logo.dart';
import '../../publishing/presentation/publish_listing_screen.dart';

/// Écran de succès post-inscription (maquette Stitch :
/// « Bienvenue sur MI CASA — Succès »).
///
/// Affiché après la configuration du profil, avant l'accueil.
/// « Explorer les annonces » mène à l'accueil avec le profil saisi ;
/// « Publier une annonce » ouvre l'assistant de publication.
class WelcomeSuccessScreen extends StatelessWidget {
  const WelcomeSuccessScreen({super.key, required this.profile});

  final UserProfile profile;

  void _goHome(BuildContext context) {
    context.go(AppRoutes.home, extra: profile);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.xl,
            AppSpacing.pageMargin,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: AppLogo(size: 44)),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 44,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGoldSoft,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    'Compte activé',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.onAccentGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Bienvenue sur MI CASA',
                textAlign: TextAlign.center,
                style: AppTypography.headlineLg.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Votre compte est prêt. Découvrez des biens vérifiés '
                'partout au Gabon ou publiez votre première annonce dès '
                'maintenant.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _benefitRow(
                context,
                Icons.verified_outlined,
                'Annonces vérifiées à Libreville, Owendo et Port-Gentil',
              ),
              const SizedBox(height: AppSpacing.sm),
              _benefitRow(
                context,
                Icons.chat_bubble_outline,
                'Messagerie directe avec propriétaires et agences',
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                key: const ValueKey('welcome_success_explore'),
                onPressed: () => _goHome(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Explorer les annonces'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: const ValueKey('welcome_success_publish'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PublishListingScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.add_home_outlined, size: 18),
                label: const Text('Publier une annonce'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _benefitRow(BuildContext context, IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

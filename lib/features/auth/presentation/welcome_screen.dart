import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_logo.dart';
import '../../profile/presentation/legal_info_screen.dart';

/// Écran d'accueil d'entrée (maquette Stitch : « Bienvenue »).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (viewport.maxHeight - AppSpacing.lg * 2).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppLogo(size: 32, color: scheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'MI CASA',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.primary,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: AspectRatio(
                          aspectRatio: 4 / 3,
                          child: Image.asset(
                            'assets/images/welcome_home.webp',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                const _WelcomeImageFallback(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.tertiary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Bienvenue chez MI CASA',
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Text(
                        'Votre marketplace immobilière de confiance pour '
                        'acheter, louer ou publier au Gabon.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      key: const ValueKey('welcome_create_account'),
                      label: 'Créer un compte',
                      onPressed: () => context.push(AppRoutes.profileChoice),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SecondaryButton(
                      key: const ValueKey('welcome_login'),
                      label: 'Se connecter',
                      onPressed: () => context.push(AppRoutes.login),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      key: const ValueKey('welcome_guest'),
                      onPressed: () => context.go(AppRoutes.home),
                      child: Text(
                        'Continuer en visiteur',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _LegalNotice(onSurfaceVariant: scheme.onSurfaceVariant),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeImageFallback extends StatelessWidget {
  const _WelcomeImageFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainerHighest],
        ),
      ),
      child: Center(
        child: Icon(Icons.home_work_outlined, size: 64, color: scheme.primary),
      ),
    );
  }
}

class _LegalNotice extends StatelessWidget {
  const _LegalNotice({required this.onSurfaceVariant});

  final Color onSurfaceVariant;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelSm.copyWith(color: onSurfaceVariant);
    final linkStyle = style.copyWith(
      decoration: TextDecoration.underline,
      color: Theme.of(context).colorScheme.primary,
    );

    void pushLegal(int tab) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LegalInfoScreen(initialTab: tab),
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: 'En continuant, vous acceptez nos '),
          TextSpan(
            text: 'CGU',
            style: linkStyle,
            recognizer: TapGestureRecognizer()..onTap = () => pushLegal(0),
          ),
          const TextSpan(text: ' et notre '),
          TextSpan(
            text: 'Politique de confidentialité',
            style: linkStyle,
            recognizer: TapGestureRecognizer()..onTap = () => pushLegal(1),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

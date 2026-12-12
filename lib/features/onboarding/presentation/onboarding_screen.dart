import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.imageFallbackIcon,
  });

  final String title;
  final String description;
  final String imageAsset;
  final IconData imageFallbackIcon;
}

const _slides = [
  _OnboardingSlideData(
    title: 'Des biens vérifiés, partout au Gabon',
    description:
        'Chaque annonce est contrôlée sur place à Libreville, Port-Gentil et '
        'Franceville pour louer ou acheter sans mauvaise surprise.',
    imageAsset: 'assets/images/onboarding_verified.webp',
    imageFallbackIcon: Icons.verified_outlined,
  ),
  _OnboardingSlideData(
    title: 'Contact direct et visites simplifiées',
    description:
        'Échangez directement avec les propriétaires et agences certifiées, '
        'et planifiez vos visites en quelques secondes.',
    imageAsset: 'assets/images/onboarding_contact.webp',
    imageFallbackIcon: Icons.forum_outlined,
  ),
  _OnboardingSlideData(
    title: 'Transactions claires et sécurisées',
    description:
        'Suivez votre dossier, vos paiements et votre contrat en toute '
        'transparence, de la première visite à la remise des clés.',
    imageAsset: 'assets/images/onboarding_secure.webp',
    imageFallbackIcon: Icons.handshake_outlined,
  ),
];

/// Onboarding en 3 slides (maquettes Stitch : « Onboarding — Slide 1/2/3 »).
///
/// En mode [review] (« Revoir l'onboarding » depuis À propos), l'écran se
/// referme par pop au lieu de naviguer vers l'accueil.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.review = false});

  final bool review;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _slides.length - 1) {
      if (widget.review) {
        Navigator.of(context).pop();
      } else {
        context.go(AppRoutes.welcome);
      }
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: const Cubic(0.2, 0, 0, 1),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            children: [
              if (widget.review)
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('onboarding_review_close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                    Expanded(
                      child: Text(
                        'Revoir l’onboarding',
                        textAlign: TextAlign.center,
                        style: AppTypography.labelLg.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      '${_index + 1} / ${_slides.length}',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                )
              else
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.go(AppRoutes.welcome),
                    child: Text(
                      'Passer',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) =>
                      _Slide(data: _slides[i], index: i, total: _slides.length),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: isLast
                    ? (widget.review ? 'Terminer' : 'Commencer')
                    : 'Suivant',
                onPressed: _next,
              ),
              if (!widget.review) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: () => context.go(AppRoutes.welcome),
                  child: Text(
                    'J’ai déjà un compte',
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.data, required this.index, required this.total});

  final _OnboardingSlideData data;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height * 0.5,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
                    data.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        _SlideImageFallback(icon: data.imageFallbackIcon),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _Dots(index: index, total: total),
            const SizedBox(height: AppSpacing.lg),
            Text(
              data.title,
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                data.description,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Étape ${index + 1} sur $total',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? scheme.primary : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlideImageFallback extends StatelessWidget {
  const _SlideImageFallback({required this.icon});

  final IconData icon;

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
      child: Center(child: Icon(icon, size: 64, color: scheme.primary)),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';
import 'support_screen.dart';

/// Une section d’un article d’aide : titre, paragraphe, puces et conseil.
class _FaqArticleSection {
  const _FaqArticleSection({
    required this.heading,
    required this.paragraph,
    this.bullets = const [],
    this.tip,
  });

  final String heading;
  final String paragraph;
  final List<String> bullets;
  final String? tip;
}

/// Un article d’aide affiché par [FaqArticleScreen].
class _FaqArticle {
  const _FaqArticle({
    required this.category,
    required this.updated,
    required this.title,
    required this.sections,
  });

  final String category;
  final String updated;
  final String title;
  final List<_FaqArticleSection> sections;
}

const List<_FaqArticle> _kFaqArticles = [
  _FaqArticle(
    category: 'Publications',
    updated: 'Mis à jour le 2 déc. 2026',
    title: 'Comment publier et vérifier une annonce sur MI CASA ?',
    sections: [
      _FaqArticleSection(
        heading: '1. Préparer les informations du bien',
        paragraph:
            'Avant de commencer les 5 étapes de création, assurez-vous '
            'de disposer des éléments suivants :',
        bullets: [
          'Entre 3 et 12 photos nettes prises en lumière naturelle.',
          'La ville et le quartier exacts (Libreville, Akanda, '
              'Port-Gentil ou Franceville).',
          'Le loyer mensuel ou le prix de vente exprimé en FCFA.',
        ],
      ),
      _FaqArticleSection(
        heading: '2. Délai de modération',
        paragraph:
            'Après soumission, votre annonce est examinée sous 24 à '
            '48 heures ouvrées. Vous recevez une notification dès '
            'qu’elle est validée, corrigée ou refusée.',
        tip:
            'Conseil : une annonce avec des photos lumineuses '
            'et un prix réaliste reçoit en moyenne 3 fois plus '
            'de contacts.',
      ),
    ],
  ),
  _FaqArticle(
    category: 'Publications',
    updated: 'Mis à jour le 2 déc. 2026',
    title: 'Délais de validation d’une annonce',
    sections: [
      _FaqArticleSection(
        heading: '1. Délai d’examen par la modération',
        paragraph:
            'Après soumission, votre annonce est examinée par notre '
            'équipe de modération sous 24 à 48 heures ouvrées. Vous '
            'recevez une notification dès que la validation est '
            'terminée.',
      ),
      _FaqArticleSection(
        heading: '2. Validation ou refus motivé',
        paragraph:
            'Votre annonce devient visible après validation, sur '
            'l’application et le site MI CASA. En cas de refus, '
            'celui-ci est toujours motivé : vous recevez le motif '
            'du refus et pouvez corriger votre annonce avant de la '
            'resoumettre.',
      ),
    ],
  ),
  _FaqArticle(
    category: 'Tarifs',
    updated: 'Mis à jour le 2 déc. 2026',
    title: 'Frais et commission',
    sections: [
      _FaqArticleSection(
        heading: '1. Publication gratuite',
        paragraph:
            'La publication d’une annonce sur MI CASA est gratuite : '
            'vous ne payez aucun frais pour mettre votre bien en '
            'ligne.',
      ),
      _FaqArticleSection(
        heading: '2. Commission et boosts optionnels',
        paragraph:
            'En cas de vente via la plateforme, la commission '
            'MI CASA de 5 % est incluse dans le prix. Les boosts '
            'optionnels, pour mettre votre annonce en avant, sont '
            'payants par Mobile Money.',
      ),
    ],
  ),
];

/// Écran « Article d’aide — FAQ » (maquette Stitch).
class FaqArticleScreen extends StatefulWidget {
  const FaqArticleScreen({super.key, this.index = 0});

  final int index;

  @override
  State<FaqArticleScreen> createState() => _FaqArticleScreenState();
}

class _FaqArticleScreenState extends State<FaqArticleScreen> {
  int? _feedback;

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final article =
        _kFaqArticles[widget.index.clamp(0, _kFaqArticles.length - 1)];

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(title: 'Aide', backKey: ValueKey('faq_back')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          article.category,
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        article.updated,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    article.title,
                    key: const ValueKey('faq_title'),
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final (sectionIndex, section)
                      in article.sections.indexed) ...[
                    if (sectionIndex > 0) const SizedBox(height: AppSpacing.md),
                    Text(
                      section.heading,
                      style: AppTypography.titleMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      section.paragraph,
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (section.bullets.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      for (final item in section.bullets)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 7),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: scheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  item,
                                  style: AppTypography.bodyMd.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (section.tip != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.accentGoldSoft,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: AppColors.accentGold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              size: 20,
                              color: AppColors.onAccentGold,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                section.tip!,
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.onAccentGold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Cet article vous a-t-il aidé ?',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_feedback == null)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('faq_helpful_yes'),
                            onPressed: () => setState(() => _feedback = 1),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onSurface,
                              side: BorderSide(color: scheme.outlineVariant),
                              minimumSize: const Size.fromHeight(44),
                              textStyle: AppTypography.labelMd,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.thumb_up_outlined, size: 18),
                            label: const Text('Oui'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('faq_helpful_no'),
                            onPressed: () => setState(() => _feedback = 0),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onSurface,
                              side: BorderSide(color: scheme.outlineVariant),
                              minimumSize: const Size.fromHeight(44),
                              textStyle: AppTypography.labelMd,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.thumb_down_outlined,
                              size: 18,
                            ),
                            label: const Text('Non'),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      key: const ValueKey('faq_feedback_thanks'),
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Merci pour votre retour !',
                            style: AppTypography.bodyMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Articles associés',
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final (index, related)
                            in _kFaqArticles.indexed) ...[
                          if (index > 0)
                            Divider(height: 1, color: scheme.outlineVariant),
                          InkWell(
                            key: ValueKey('faq_related_$index'),
                            onTap: () =>
                                _push(context, FaqArticleScreen(index: index)),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      related.title,
                                      style: AppTypography.labelMd.copyWith(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Besoin d’aide supplémentaire ?',
                                style: AppTypography.labelMd.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                'Notre équipe vous répond sous 24 h.',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          key: const ValueKey('faq_support'),
                          onPressed: () =>
                              _push(context, const SupportScreen()),
                          style: FilledButton.styleFrom(
                            textStyle: AppTypography.labelSm,
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: const Text('Contacter le support'),
                        ),
                      ],
                    ),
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

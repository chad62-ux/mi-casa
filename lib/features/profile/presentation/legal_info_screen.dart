import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'profile_widgets.dart';

const _documents = <List<(String, String)>>[
  [
    (
      '1. Objet',
      'Les présentes Conditions Générales d’Utilisation régissent l’accès '
          'et l’usage de la plateforme immobilière MI CASA au Gabon, pour les '
          'particuliers, propriétaires et agences.',
    ),
    (
      '2. Publication d’annonces',
      'Chaque annonce publiée doit présenter des informations exactes sur '
          'le bien, sa localisation et son tarif en FCFA. MI CASA se réserve '
          'le droit de modérer tout contenu non conforme.',
    ),
    (
      '3. Paiements et boosts',
      'Les options de mise en avant et abonnements agence sont réglés via '
          'Airtel Money ou Moov Money et activés dès confirmation de '
          'l’opérateur.',
    ),
  ],
  [
    (
      '1. Données collectées',
      'Nous collectons uniquement les données nécessaires à la création '
          'de votre compte, à la mise en relation et à la vérification des '
          'agences partenaires.',
    ),
    (
      '2. Sécurité et conservation',
      'Vos justificatifs et échanges sont protégés par chiffrement et ne '
          'sont jamais vendus à des tiers.',
    ),
    (
      '3. Vos droits',
      'Vous pouvez consulter, rectifier ou supprimer vos données '
          'personnelles depuis les paramètres de votre compte.',
    ),
  ],
  [
    (
      '1. Éditeur',
      'MI CASA Gabon SARL — Quartier Batterie IV, Libreville, Gabon. '
          'RCCM : GA-LBV-2025-B-04821.',
    ),
    (
      '2. Direction de publication',
      'Direction générale MI CASA Gabon. Contact officiel : '
          'legal@micasa.ga.',
    ),
    (
      '3. Hébergement',
      'Infrastructure cloud sécurisée conforme aux standards '
          'internationaux de disponibilité et de protection des données.',
    ),
  ],
];

const _tabLabels = ['CGU', 'Confidentialité', 'Mentions'];

/// Informations légales (maquette Stitch : « Informations légales »).
class LegalInfoScreen extends StatefulWidget {
  const LegalInfoScreen({super.key, this.initialTab = 0});

  /// 0 = CGU, 1 = Confidentialité, 2 = Mentions légales.
  final int initialTab;

  @override
  State<LegalInfoScreen> createState() => _LegalInfoScreenState();
}

class _LegalInfoScreenState extends State<LegalInfoScreen> {
  late int _tab = widget.initialTab.clamp(0, 2);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sections = _documents[_tab];

    return Scaffold(
      body: Column(
        children: [
          const ProfileSubHeader(
            title: 'Informations légales',
            backKey: ValueKey('legal_back'),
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
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < _tabLabels.length; i++) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Semantics(
                              selected: _tab == i,
                              button: true,
                              label: _tabLabels[i],
                              child: InkWell(
                                key: ValueKey('legal_tab_$i'),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                onTap: () => setState(() => _tab = i),
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.sm,
                                    horizontal: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _tab == i
                                        ? AppColors.deepGreen
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: Text(
                                    _tabLabels[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.labelSm.copyWith(
                                      color: _tab == i
                                          ? AppColors.onDeepGreen
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Dernière mise à jour : 01 déc. 2026',
                    style: AppTypography.labelSm.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < sections.length; i++) ...[
                          if (i > 0) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Divider(height: 1, color: scheme.outlineVariant),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          Text(
                            sections[i].$1,
                            style: AppTypography.titleMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            sections[i].$2,
                            style: AppTypography.bodyMd.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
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

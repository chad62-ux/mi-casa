import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/property_image.dart';

/// Écran « Annonce introuvable » (maquette Stitch).
class ListingNotFoundScreen extends StatelessWidget {
  const ListingNotFoundScreen({super.key, this.onOpenListing});

  final ValueChanged<String>? onOpenListing;

  static const _nearby = [
    (
      id: 'appartement-batterie-iv',
      title: 'Appartement 3 pièces — Batterie IV',
      meta: 'Libreville • 115 m²',
      price: '650 000 FCFA',
      suffix: '/ mois',
      asset: 'assets/images/property_apartment.webp',
    ),
    (
      id: 'duplex-angondje',
      title: 'Duplex moderne — Angondjé',
      meta: 'Libreville • 4 ch. • 240 m²',
      price: '145 000 000 FCFA',
      suffix: '',
      asset: 'assets/images/property_duplex.webp',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.sm,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('not_found_back'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Retour',
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Annonce',
                    style: AppTypography.headlineMd.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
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
                    Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 36,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Cette annonce n’est plus disponible',
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Le propriétaire l’a peut-être retirée ou ce bien a déjà '
                      'trouvé preneur.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton.icon(
                      key: const ValueKey('not_found_home'),
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        textStyle: AppTypography.labelLg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      icon: const Icon(Icons.home_outlined, size: 20),
                      label: const Text('Retour à l’accueil'),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'À découvrir à proximité',
                            style: AppTypography.titleMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('not_found_see_all'),
                          onPressed: () =>
                              Navigator.of(context).popUntil((r) => r.isFirst),
                          child: const Text('Tout voir'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final item in _nearby) ...[
                      _NearbyCard(
                        key: ValueKey('not_found_${item.id}'),
                        onTap: () => onOpenListing?.call(item.id),
                        title: item.title,
                        meta: item.meta,
                        price: item.price,
                        suffix: item.suffix,
                        asset: item.asset,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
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

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({
    super.key,
    required this.title,
    required this.meta,
    required this.price,
    required this.suffix,
    required this.asset,
    required this.onTap,
  });

  final String title;
  final String meta;
  final String price;
  final String suffix;
  final String asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.lg),
                ),
                child: SizedBox(
                  width: 96,
                  height: 84,
                  child: PropertyImage(asset: asset, cacheWidth: 192),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          text: price,
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            if (suffix.isNotEmpty)
                              TextSpan(
                                text: ' $suffix',
                                style: AppTypography.labelSm.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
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
        ),
      ),
    );
  }
}

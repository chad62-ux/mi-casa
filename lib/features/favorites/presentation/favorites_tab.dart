import 'package:flutter/material.dart';

import '../../../core/models/listing.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../../search/data/demo_listings.dart';

/// Onglet Favoris (maquette Stitch : « Mes favoris »).
class FavoritesTab extends StatelessWidget {
  const FavoritesTab({
    super.key,
    required this.favorites,
    required this.onExplore,
    required this.onOpenListing,
  });

  final FavoritesController favorites;
  final VoidCallback onExplore;
  final ValueChanged<Listing> onOpenListing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: favorites,
      builder: (context, _) {
        final saved = demoListings
            .where((listing) => favorites.contains(listing.id))
            .toList();

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Mes favoris',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          key: const ValueKey('favorites_count'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentGoldSoft,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            '${saved.length}',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onAccentGold,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (saved.isNotEmpty)
                    TextButton(
                      key: const ValueKey('favorites_clear'),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Tout effacer ?'),
                            content: const Text(
                              'Vos favoris seront retirés de la liste.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(false),
                                child: const Text('Annuler'),
                              ),
                              TextButton(
                                key: const ValueKey('favorites_clear_confirm'),
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                child: const Text('Effacer'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) favorites.clear();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Tout effacer',
                        style: AppTypography.labelMd.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: saved.isEmpty
                  ? _EmptyFavorites(onExplore: onExplore)
                  : GridView.builder(
                      key: const ValueKey('favorites_grid'),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageMargin,
                        AppSpacing.lg,
                        AppSpacing.pageMargin,
                        AppSpacing.lg,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                            mainAxisExtent: 236,
                          ),
                      itemCount: saved.length,
                      itemBuilder: (context, i) => _FavoriteCard(
                        key: ValueKey('favorites_card_${saved[i].id}'),
                        listing: saved[i],
                        onRemove: () => favorites.remove(saved[i].id),
                        onTap: () => onOpenListing(saved[i]),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    super.key,
    required this.listing,
    required this.onRemove,
    required this.onTap,
  });

  final Listing listing;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 144,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PropertyImage(asset: listing.imageAsset, cacheWidth: 420),
                    if (listing.badge != ListingBadge.none)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: listing.badge == ListingBadge.premium
                            ? const ListingBadgeChip(
                                label: 'Premium',
                                icon: Icons.star,
                              )
                            : const ListingBadgeChip(
                                label: 'Vérifié',
                                icon: Icons.verified,
                              ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleIconButton(
                        key: ValueKey('favorites_remove_${listing.id}'),
                        icon: Icons.favorite,
                        tooltip: 'Retirer des favoris',
                        size: 32,
                        iconSize: 18,
                        backgroundColor: AppColors.surfaceWhite,
                        foregroundColor: AppColors.deepGreen,
                        onPressed: onRemove,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            listing.displayPriceLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            listing.compactTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        listing.favoriteSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: scheme.onSurfaceVariant,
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

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.favorite,
                        size: 40,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.accentGoldSoft,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.accentGold),
                      ),
                      child: const Icon(
                        Icons.home,
                        size: 18,
                        color: AppColors.onAccentGold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Aucun bien enregistré',
              key: const ValueKey('favorites_empty'),
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Touchez le cœur sur une annonce pour la retrouver facilement ici.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('favorites_explore'),
                onPressed: onExplore,
                child: const Text('Explorer les annonces'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

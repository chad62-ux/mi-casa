import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/models/listing.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../../listing/presentation/listing_detail_screen.dart';
import '../../search/data/demo_listings.dart';

/// Profil public d'une agence (maquette Stitch : « Profil agence »).
class AgencyProfileScreen extends StatefulWidget {
  const AgencyProfileScreen({super.key, this.onOpenListing});

  final ValueChanged<Listing>? onOpenListing;

  @override
  State<AgencyProfileScreen> createState() => _AgencyProfileScreenState();
}

class _AgencyProfileScreenState extends State<AgencyProfileScreen> {
  int _tab = 0;

  String _shortPrice(Listing listing) {
    switch (listing.id) {
      case 'villa-sabliere':
        return '1,45M FCFA';
      case 'appartement-batterie-iv':
        return '680k FCFA';
      case 'duplex-angondje':
        return '520k FCFA';
      case 'bureau-centre-ville':
        return '950k FCFA';
      default:
        return listing.priceLabel;
    }
  }

  String _agencyTitle(Listing listing) {
    switch (listing.id) {
      case 'villa-sabliere':
        return 'Villa Sablière';
      case 'appartement-batterie-iv':
        return 'Appt. Batterie IV';
      case 'duplex-angondje':
        return 'Duplex Angondjé';
      case 'bureau-centre-ville':
        return 'Bureau Centre';
      default:
        return listing.compactTitle;
    }
  }

  String _specs(Listing listing) {
    final parts = <String>[];
    if (listing.bedrooms != null) parts.add('${listing.bedrooms} ch');
    if (listing.area != null) parts.add('${listing.area} m²');
    return parts.join(' · ');
  }

  Future<void> _shareAgencyProfile() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text:
              'Découvrez Estuaire Immobilier, agence immobilière vérifiée '
              'à Libreville, Gabon, sur MI CASA.',
          subject: 'Estuaire Immobilier',
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Partage du profil indisponible')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleIconButton(
                      key: const ValueKey('agency_back'),
                      icon: Icons.arrow_back,
                      tooltip: 'Retour',
                      size: 40,
                      iconSize: 20,
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurfaceVariant,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    CircleIconButton(
                      key: const ValueKey('agency_share'),
                      icon: Icons.share_outlined,
                      tooltip: 'Partager le profil',
                      size: 40,
                      iconSize: 20,
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurfaceVariant,
                      onPressed: _shareAgencyProfile,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.xs,
                  AppSpacing.pageMargin,
                  0,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentGold,
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/avatar_nadia.webp',
                        fit: BoxFit.cover,
                        cacheWidth: 240,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: scheme.primaryContainer,
                          child: Center(
                            child: Icon(
                              Icons.person,
                              size: 36,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Estuaire Immobilier',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineMd.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(Icons.verified, size: 20, color: scheme.primary),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Libreville, Gabon',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Agence agréée spécialisée dans la location et la '
                      'vente de biens résidentiels et professionnels vérifiés '
                      'à Libreville.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        _AgencyStat(
                          value: '${demoListings.length}',
                          label: 'Annonces',
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _AgencyStat(value: '< 2 h', label: 'Réponse moy.'),
                        const SizedBox(width: AppSpacing.sm),
                        _AgencyStat(value: '2023', label: 'Membre depuis'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                child: Row(
                  children: [
                    _AgencyTab(
                      key: const ValueKey('agency_tab_listings'),
                      label: 'Annonces',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _AgencyTab(
                      key: const ValueKey('agency_tab_about'),
                      label: 'À propos',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ],
                ),
              ),
              if (_tab == 0)
                Padding(
                  key: const ValueKey('agency_panel_listings'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.md,
                    AppSpacing.pageMargin,
                    0,
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisSpacing: AppSpacing.sm,
                          mainAxisExtent: 196,
                        ),
                    itemCount: demoListings.length,
                    itemBuilder: (context, i) {
                      final listing = demoListings[i];
                      return _AgencyListingCard(
                        key: ValueKey('agency_listing_${listing.id}'),
                        listing: listing,
                        priceLabel: _shortPrice(listing),
                        title: _agencyTitle(listing),
                        specs: _specs(listing),
                        onTap: widget.onOpenListing == null
                            ? () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ListingDetailScreen(
                                      listing: listing,
                                      favorites: FavoritesController(),
                                    ),
                                  ),
                                );
                              }
                            : () => widget.onOpenListing!(listing),
                      );
                    },
                  ),
                )
              else
                Padding(
                  key: const ValueKey('agency_panel_about'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.md,
                    AppSpacing.pageMargin,
                    0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informations de l’agence',
                          style: AppTypography.labelLg.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Estuaire Immobilier accompagne les particuliers et '
                          'entreprises à Libreville, Akanda et Owendo depuis '
                          '2023 pour la location, l’achat et la gestion '
                          'locative.',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Quartier : Batterie IV, Libreville',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Horaires : Lun – Sam · 08h30 – 18h00',
                          style: AppTypography.bodyMd.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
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

class _AgencyStat extends StatelessWidget {
  const _AgencyStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.titleMd.copyWith(
                color: scheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgencyTab extends StatelessWidget {
  const _AgencyTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AgencyListingCard extends StatelessWidget {
  const _AgencyListingCard({
    super.key,
    required this.listing,
    required this.priceLabel,
    required this.title,
    required this.specs,
    required this.onTap,
  });

  final Listing listing;
  final String priceLabel;
  final String title;
  final String specs;
  final VoidCallback? onTap;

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
                height: 112,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PropertyImage(
                      asset: listing.imageAsset,
                      cacheWidth: 420,
                      fallbackIconSize: 32,
                    ),
                    if (listing.badge != ListingBadge.none)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: listing.id == 'villa-sabliere'
                                ? AppColors.accentGold
                                : AppColors.deepGreen,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            listing.id == 'villa-sabliere'
                                ? 'Premium'
                                : 'Vérifié',
                            style: AppTypography.labelSm.copyWith(
                              color: listing.id == 'villa-sabliere'
                                  ? AppColors.onAccentGold
                                  : AppColors.onDeepGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      priceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      specs,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

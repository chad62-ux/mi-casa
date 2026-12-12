import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/models/listing.dart';
import '../../../core/state/favorites_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../../messages/presentation/discussion_screen.dart';
import '../../profile/presentation/agency_profile_screen.dart';
import 'contact_agent_sheet.dart';
import 'share_listing_sheet.dart';
import '../../search/data/demo_listings.dart';
import '../../search/presentation/map_listings_screen.dart';
import '../../search/presentation/search_tab.dart';
import 'photo_gallery_screen.dart';
import 'report_listing_screen.dart';

/// Détail d'une annonce (maquette Stitch : « Détail du bien »).
///
/// En mode [preview] (maquette « Aperçu de l'annonce »), une bannière
/// indique que l'annonce n'est visible que par son propriétaire et le pied
/// propose « Modifier » au lieu de « Contacter ».
class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({
    super.key,
    required this.listing,
    required this.favorites,
    this.onOpenListing,
    this.preview = false,
    this.onEdit,
  });

  final Listing listing;
  final FavoritesController favorites;

  /// Ouvre le détail d'un bien similaire empilé par-dessus celui-ci.
  final ValueChanged<Listing>? onOpenListing;

  /// Affiche la variante « Aperçu » réservée au propriétaire.
  final bool preview;

  /// Action du bouton Modifier (mode aperçu uniquement).
  final VoidCallback? onEdit;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  late final List<String> _photos = _buildGallery();
  int _photoIndex = 0;
  bool _descriptionExpanded = false;

  List<String> _buildGallery() {
    // Une seule photo par annonce en démo : pas d'images d'autres biens
    // présentées comme celles-ci.
    return [widget.listing.imageAsset];
  }

  Listing get listing => widget.listing;

  @override
  void initState() {
    super.initState();
    analytics.track('listing_view', {
      'listing_id': listing.id,
      'ville': listing.city,
      'prix': listing.price,
    });
  }

  String get _district {
    switch (listing.id) {
      case 'villa-sabliere':
        return 'Estuaire';
      case 'appartement-batterie-iv':
        return 'Baie des Rois';
      case 'duplex-angondje':
        return 'Akanda Nord';
      default:
        return listing.city;
    }
  }

  String get _descriptionStart {
    if (listing.description.isNotEmpty) return listing.description;
    switch (listing.id) {
      case 'villa-sabliere':
        return 'Située dans un secteur résidentiel calme de la Sablière, '
            'cette villa lumineuse offre un vaste séjour ouvrant sur une '
            'terrasse avec piscine, une cuisine équipée et un groupe '
            'électrogène.';
      case 'appartement-batterie-iv':
        return 'Appartement lumineux avec une vue panoramique sur la mer, '
            'à deux pas des commerces de Batterie IV. Séjour ouvert sur un '
            'balcon, cuisine équipée et climatisation dans toutes les '
            'chambres.';
      case 'duplex-angondje':
        return 'Duplex familial sécurisé à Angondjé, avec jardin privatif '
            'et espaces de vie généreux pour toute la famille.';
      default:
        return 'Plateau de bureau lumineux au cœur du Centre-ville, '
            'idéal pour une équipe en croissance, avec accès facile aux '
            'services et aux transports.';
    }
  }

  static const _descriptionMore =
      ' Gardiennage 24h/24, forage d’eau autonome, parking couvert pour '
      'trois véhicules et accès rapide aux plages et écoles '
      'internationales.';

  void _openGallery(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PhotoGalleryScreen(photos: _photos, initialIndex: index),
      ),
    );
  }

  void _openDiscussion() {
    analytics.track('contact_click', {
      'canal': 'chat',
      'listing_id': listing.id,
    });
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DiscussionScreen(
          contactId: 'nadia',
          onListingTap: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _openContactSheet() {
    showContactAgentSheet(
      context,
      listingTitle: listing.title,
      onMessage: _openDiscussion,
      onWhatsApp: _openWhatsApp,
      onCall: _callAgent,
    );
  }

  /// Numéro de démonstration de l'agent (Nadia Obiang, +241 077 45 12 89).
  static const _agentPhoneDigits = '24177451289';

  Future<void> _openWhatsApp() async {
    analytics.track('contact_click', {
      'canal': 'whatsapp',
      'listing_id': listing.id,
    });
    final messenger = ScaffoldMessenger.of(context);
    final text = Uri.encodeComponent(
      'Bonjour, votre annonce ${listing.title} m’intéresse.',
    );
    try {
      final ok = await launchUrl(
        Uri.parse('https://wa.me/$_agentPhoneDigits?text=$text'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('WhatsApp non disponible sur cet appareil'),
          ),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('WhatsApp non disponible sur cet appareil'),
        ),
      );
    }
  }

  Future<void> _callAgent() async {
    analytics.track('contact_click', {
      'canal': 'tel',
      'listing_id': listing.id,
    });
    final messenger = ScaffoldMessenger.of(context);
    // En web, tel: déclenche un dialogue navigateur bloquant : on explique
    // plutôt que de lancer le composeur (mobile inchangé).
    if (kIsWeb) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Les appels sont disponibles dans l’application mobile',
          ),
        ),
      );
      return;
    }
    try {
      final ok = await launchUrl(Uri.parse('tel:+$_agentPhoneDigits'));
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Appel impossible pour le moment')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Appel impossible pour le moment')),
      );
    }
  }

  void _openShareSheet() {
    showShareListingSheet(context, listing);
  }

  /// Variante « Loué » : le numéro de l'agent reste masqué, seuls des
  /// biens similaires comparables peuvent être proposés à l'appel.
  void _showMaskedNumber() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Appeler l’agent'),
        content: Text(
          'Numéro masqué : +241 077 •• •• 89\n\n'
          'Ce bien est déjà ${listing.sold ? 'vendu' : 'loué'}. '
          'L’agent pourra vous proposer des biens similaires disponibles '
          'à Libreville.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _openAgencyProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AgencyProfileScreen(onOpenListing: widget.onOpenListing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          if (widget.preview) const _PreviewBanner(),
          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PhotoHeader(
                        photos: _photos,
                        index: _photoIndex,
                        onPageChanged: (i) => setState(() => _photoIndex = i),
                        onBack: () => Navigator.of(context).canPop()
                            ? Navigator.of(context).pop()
                            : null,
                        onShare: _openShareSheet,
                        onPhotoTap: _openGallery,
                        favorites: widget.favorites,
                        listingId: listing.id,
                        showActions: !widget.preview,
                        rented: listing.rented && !widget.preview,
                        sold: listing.sold && !widget.preview,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageMargin,
                          AppSpacing.lg,
                          AppSpacing.pageMargin,
                          AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TitleBlock(
                              listing: listing,
                              district: _district,
                              preview: widget.preview,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _Features(listing: listing),
                            const SizedBox(height: AppSpacing.lg),
                            _Description(
                              start: _descriptionStart,
                              more:
                                  (listing.kind == ListingKind.land ||
                                      listing.kind == ListingKind.office ||
                                      listing.kind == ListingKind.commercial)
                                  ? ''
                                  : _descriptionMore,
                              expanded: _descriptionExpanded,
                              onToggle: () => setState(
                                () => _descriptionExpanded =
                                    !_descriptionExpanded,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _Location(
                              listing: listing,
                              preview: widget.preview,
                              onOpenMap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => MapListingsScreen(
                                      onOpenListing: widget.onOpenListing,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _AgentCard(
                              onViewProfile: _openAgencyProfile,
                              showProfileButton: !widget.preview,
                            ),
                            if (!widget.preview) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Center(
                                child: TextButton.icon(
                                  key: const ValueKey('detail_report'),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const ReportListingScreen(),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    textStyle: AppTypography.labelMd,
                                  ),
                                  icon: const Icon(
                                    Icons.flag_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Signaler cette annonce'),
                                ),
                              ),
                            ],
                            if (!widget.preview) ...[
                              const SizedBox(height: AppSpacing.lg),
                              _SimilarListings(
                                current: listing,
                                favorites: widget.favorites,
                                onOpen: widget.onOpenListing,
                                availableOnly: listing.rented || listing.sold,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: widget.preview
                      ? _PreviewBar(onEdit: widget.onEdit ?? () {})
                      : (listing.rented || listing.sold)
                      ? _RentedBottomBar(
                          onCall: _showMaskedNumber,
                          onMessage: _openDiscussion,
                          sold: listing.sold,
                        )
                      : _BottomBar(
                          onContact: _openContactSheet,
                          onWhatsApp: _openWhatsApp,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({
    required this.photos,
    required this.index,
    required this.onPageChanged,
    required this.onBack,
    required this.onShare,
    required this.onPhotoTap,
    required this.favorites,
    required this.listingId,
    this.showActions = true,
    this.rented = false,
    this.sold = false,
  });

  final List<String> photos;
  final int index;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final ValueChanged<int> onPhotoTap;
  final FavoritesController favorites;
  final String listingId;
  final bool showActions;

  /// Badge « Loué » sur la photo (maquette « Détail du bien — Loué »).
  final bool rented;

  /// Badge « Vendu » sur la photo (flux vendeur « Marquer vendu »).
  final bool sold;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 288,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            key: const ValueKey('detail_gallery'),
            itemCount: photos.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, i) => GestureDetector(
              key: ValueKey('detail_photo_$i'),
              onTap: () => onPhotoTap(i),
              child: PropertyImage(
                asset: photos[i],
                cacheWidth: 780,
                fallbackIconSize: 56,
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: CircleIconButton(
              key: const ValueKey('detail_back'),
              icon: Icons.arrow_back,
              tooltip: 'Retour',
              size: 40,
              iconSize: 20,
              backgroundColor: AppColors.surfaceWhite,
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              onPressed: onBack,
            ),
          ),
          if (rented)
            Positioned(
              top: 64,
              left: 16,
              child: Container(
                key: const ValueKey('detail_rented_badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.deepGreen,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.key_outlined,
                      size: 14,
                      color: AppColors.accentGold,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Loué',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onDeepGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (sold)
            Positioned(
              top: 64,
              left: 16,
              child: Container(
                key: const ValueKey('detail_sold_badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.deepGreen,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sell_outlined,
                      size: 14,
                      color: AppColors.accentGold,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Vendu',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onDeepGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (showActions)
            Positioned(
              top: 16,
              right: 16,
              child: Row(
                children: [
                  CircleIconButton(
                    key: const ValueKey('detail_share'),
                    icon: Icons.share_outlined,
                    tooltip: 'Partager l’annonce',
                    size: 40,
                    iconSize: 20,
                    backgroundColor: AppColors.surfaceWhite,
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    onPressed: onShare,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AnimatedBuilder(
                    animation: favorites,
                    builder: (context, _) {
                      final isFavorite = favorites.contains(listingId);
                      return CircleIconButton(
                        key: const ValueKey('detail_favorite'),
                        icon: isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        tooltip: isFavorite
                            ? 'Retirer des favoris'
                            : 'Ajouter aux favoris',
                        size: 40,
                        iconSize: 20,
                        backgroundColor: AppColors.surfaceWhite,
                        foregroundColor: isFavorite
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                        onPressed: () => favorites.toggle(listingId),
                      );
                    },
                  ),
                ],
              ),
            ),
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              key: const ValueKey('detail_photo_counter'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.deepGreen,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '${index + 1} / ${photos.length}',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onDeepGreen,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.listing,
    required this.district,
    this.preview = false,
  });

  final Listing listing;
  final String district;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: preview ? scheme.primaryContainer : scheme.primary,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                listing.forSale ? 'Vente' : 'Location',
                style: AppTypography.labelSm.copyWith(
                  color: preview ? scheme.onPrimaryContainer : scheme.onPrimary,
                ),
              ),
            ),
            if (listing.rented)
              Container(
                key: const ValueKey('detail_rented_chip'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.key_outlined,
                      size: 14,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Loué · Indisponible',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            if (listing.sold)
              Container(
                key: const ValueKey('detail_sold_chip'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sell_outlined,
                      size: 14,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Vendu · Indisponible',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            if (!listing.rented &&
                !listing.sold &&
                listing.badge != ListingBadge.none)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentGoldSoft,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, size: 14, color: scheme.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Bien vérifié',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onAccentGold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          listing.forSale ? listing.priceLabel : listing.monthlyPriceLabel,
          key: const ValueKey('detail_price'),
          style: AppTypography.headlineMd.copyWith(
            color: scheme.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          listing.title,
          style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Icon(Icons.location_on, size: 16, color: scheme.primary),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                '${listing.fullLocation} · $district',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Features extends StatelessWidget {
  const _Features({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final features = <(IconData, String, String)>[
      if (listing.area != null)
        (Icons.square_foot, '${listing.area} m²', 'Surface'),
      if (listing.bedrooms != null)
        (Icons.bed_outlined, '${listing.bedrooms}', 'Chambres'),
      if (listing.bathrooms != null)
        (Icons.bathtub_outlined, '${listing.bathrooms}', 'Salles d’eau'),
      (Icons.chair_outlined, listing.furnished ? 'Oui' : 'Non', 'Meublé'),
    ];

    return Row(
      children: [
        for (var i = 0; i < features.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                children: [
                  Icon(features[i].$1, size: 20, color: scheme.primary),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    features[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    features[i].$3,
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
      ],
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({
    required this.start,
    required this.more,
    required this.expanded,
    required this.onToggle,
  });

  final String start;
  final String more;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          expanded ? '$start$more' : start,
          key: const ValueKey('detail_description'),
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (more.isNotEmpty)
          TextButton(
            key: const ValueKey('detail_description_toggle'),
            onPressed: onToggle,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              expanded ? 'Lire moins' : 'Lire la suite',
              style: AppTypography.labelMd.copyWith(color: scheme.primary),
            ),
          ),
      ],
    );
  }
}

class _Location extends StatelessWidget {
  const _Location({
    required this.listing,
    this.preview = false,
    this.onOpenMap,
  });

  final Listing listing;
  final bool preview;
  final VoidCallback? onOpenMap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Localisation',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (preview)
              Text(
                listing.fullLocation,
                style: AppTypography.labelMd.copyWith(color: scheme.primary),
              )
            else
              TextButton(
                key: const ValueKey('detail_map_link'),
                onPressed:
                    onOpenMap ??
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MapListingsScreen(),
                        ),
                      );
                    },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Voir sur la carte',
                  style: AppTypography.labelMd.copyWith(color: scheme.primary),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          height: 144,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const PropertyImage(
                asset: 'assets/images/map_libreville.webp',
                cacheWidth: 780,
                fallbackIconSize: 36,
              ),
              Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.deepGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentGold, width: 2),
                  ),
                  child: const Icon(
                    Icons.home,
                    size: 20,
                    color: AppColors.onDeepGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.onViewProfile,
    this.showProfileButton = true,
  });

  final VoidCallback onViewProfile;
  final bool showProfileButton;

  @override
  Widget build(BuildContext context) {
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
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentGold, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/avatar_nadia.webp',
              fit: BoxFit.cover,
              cacheWidth: 168,
              errorBuilder: (_, _, _) => ColoredBox(
                color: scheme.primaryContainer,
                child: Center(child: Icon(Icons.person, color: scheme.primary)),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Nadia Obiang',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLg.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(Icons.verified, size: 16, color: scheme.primary),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Estuaire Immobilier · ${demoListings.length} annonces',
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
          if (showProfileButton) ...[
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              key: const ValueKey('detail_agent_profile'),
              onPressed: onViewProfile,
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.primary,
                side: BorderSide(color: scheme.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                minimumSize: const Size(0, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: AppTypography.labelSm,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text('Voir le profil'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SimilarListings extends StatelessWidget {
  const _SimilarListings({
    required this.current,
    required this.favorites,
    required this.onOpen,
    this.availableOnly = false,
  });

  final Listing current;
  final FavoritesController favorites;
  final ValueChanged<Listing>? onOpen;

  /// Variante « bien loué » : seuls les biens disponibles sont proposés,
  /// avec le libellé et le lien « Tout voir » des maquettes.
  final bool availableOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Tri par vraie similarité : même type d'abord, puis même ville.
    final candidates = demoListings
        .where(
          (listing) =>
              listing.id != current.id &&
              !(availableOnly && (listing.rented || listing.sold)),
        )
        .toList();
    int similarityScore(Listing listing) {
      if (listing.kind == current.kind) return 0;
      if (listing.city == current.city) return 1;
      return 2;
    }

    candidates.sort((a, b) => similarityScore(a).compareTo(similarityScore(b)));
    final similar = candidates.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                availableOnly
                    ? 'Biens similaires disponibles'
                    : 'Biens similaires',
                style: AppTypography.labelLg.copyWith(color: scheme.onSurface),
              ),
            ),
            if (availableOnly)
              TextButton(
                key: const ValueKey('detail_similar_see_all'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: SearchTab(
                        favorites: favorites,
                        onOpenListing: onOpen,
                      ),
                    ),
                  ),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Tout voir'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: availableOnly ? 240 : 212,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: similar.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final listing = similar[i];
              return SizedBox(
                width: 256,
                child: Material(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('detail_similar_${listing.id}'),
                    onTap: onOpen == null ? null : () => onOpen!(listing),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 128,
                            width: double.infinity,
                            child: PropertyImage(
                              asset: listing.imageAsset,
                              cacheWidth: 512,
                              fallbackIconSize: 32,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (availableOnly) ...[
                                  Text(
                                    listing.forSale
                                        ? 'Disponible · Vente'
                                        : 'Disponible · Location',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.labelSm.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                                Text(
                                  listing.forSale
                                      ? listing.priceLabel
                                      : listing.monthlyPriceLabel,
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
                                const SizedBox(height: 2),
                                Text(
                                  listing.fullLocation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Bandeau supérieur du mode aperçu (« visible par vous uniquement »).
class _PreviewBanner extends StatelessWidget {
  const _PreviewBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('detail_preview_banner'),
      width: double.infinity,
      color: AppColors.deepGreen,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.visibility_outlined,
            size: 16,
            color: AppColors.accentGold,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              'Aperçu – visible par vous uniquement',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onDeepGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pied du mode aperçu : bouton « Modifier » plein largeur.
class _PreviewBar extends StatelessWidget {
  const _PreviewBar({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: FilledButton.icon(
          key: const ValueKey('detail_preview_edit'),
          onPressed: onEdit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Modifier'),
        ),
      ),
    );
  }
}

/// Pied de la variante « bien loué » : bandeau d'indisponibilité puis
/// actions directes Appeler / Message (maquette « Détail du bien — Loué »).
class _RentedBottomBar extends StatelessWidget {
  const _RentedBottomBar({
    required this.onCall,
    required this.onMessage,
    this.sold = false,
  });

  final VoidCallback onCall;
  final VoidCallback onMessage;

  /// Variante « vendu » : même barre, libellé adapté au flux vendeur.
  final bool sold;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.md,
        AppSpacing.pageMargin,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 18, color: scheme.error),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    sold
                        ? 'Ce bien a été vendu'
                        : 'Ce bien n’est plus disponible',
                    key: ValueKey(
                      sold ? 'detail_sold_banner' : 'detail_rented_banner',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('detail_call'),
                    onPressed: onCall,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.call, size: 18),
                    label: const Text('Appeler'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('detail_message'),
                    onPressed: onMessage,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: const Text('Message'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onContact, required this.onWhatsApp});

  final VoidCallback onContact;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.md,
        AppSpacing.pageMargin,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: FilledButton(
                key: const ValueKey('detail_contact'),
                onPressed: onContact,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Contacter'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Material(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
                key: const ValueKey('detail_whatsapp'),
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: onWhatsApp,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.chat_bubble_outline,
                    size: 24,
                    color: scheme.onPrimaryContainer,
                    semanticLabel: 'Contacter sur WhatsApp',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

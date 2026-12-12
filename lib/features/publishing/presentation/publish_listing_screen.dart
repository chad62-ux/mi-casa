import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/models/listing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/circle_icon_button.dart';
import '../../../core/widgets/property_image.dart';
import '../domain/listing_draft.dart';
import '../domain/my_listing_status.dart';
import 'listing_submitted_screen.dart';
import 'my_listings_screen.dart';

class _PhotoItem {
  _PhotoItem(this.id, this.asset, {this.bytes});

  final int id;
  final String asset;

  /// Photo réellement sélectionnée dans la galerie (sinon [asset] démo).
  final Uint8List? bytes;
}

/// Assistant de publication d'annonce en 5 étapes (maquettes Stitch :
/// « Nouvelle annonce »).
class PublishListingScreen extends StatefulWidget {
  const PublishListingScreen({super.key, this.initialListing});

  /// Annonce à modifier : l'assistant démarre pré-rempli depuis ce
  /// listing (null pour une création).
  final Listing? initialListing;

  @override
  State<PublishListingScreen> createState() => _PublishListingScreenState();
}

class _PublishListingScreenState extends State<PublishListingScreen> {
  static const _titles = [
    'Nouvelle annonce',
    'Localisation',
    'Détails du bien',
    'Photos',
    'Récapitulatif',
  ];
  static const _cities = [
    'Libreville',
    'Owendo',
    'Port-Gentil',
    'Franceville',
    'Lambaréné',
    'Oyem',
  ];
  static const _districts = [
    'La Sablière',
    'Batterie IV',
    'Angondjé',
    'Centre-ville',
    'Louis',
    'Glass',
    'Nzeng-Ayong',
  ];
  static const _categories = <(String, IconData)>[
    ('Maison', Icons.home),
    ('Appartement', Icons.apartment),
    ('Terrain', Icons.landscape),
    ('Bureau', Icons.business_center),
    ('Commerce', Icons.storefront),
  ];
  static const _photoCycle = [
    'assets/images/property_villa.webp',
    'assets/images/property_apartment.webp',
    'assets/images/property_duplex.webp',
    'assets/images/property_office.webp',
  ];

  late final ListingDraft _draft;
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  final _surfaceController = TextEditingController();
  final _descriptionController = TextEditingController();

  int _step = 0;
  Offset _pinFraction = const Offset(0.5, 0.5);
  bool _certified = false;
  late final List<_PhotoItem> _photos;
  int? _uploadingId;
  Timer? _uploadTimer;
  int _nextPhotoId = 0;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialListing != null
        ? ListingDraft.fromListing(widget.initialListing!)
        : ListingDraft();
    _addressController.text = _draft.address;
    _priceController.text = ListingDraft.formatPrice(_draft.price);
    _surfaceController.text = '${_draft.area}';
    _descriptionController.text = _draft.description;
    _photos = [
      for (final asset in _draft.photos) _PhotoItem(_nextPhotoId++, asset),
    ];
    if (_photos.isNotEmpty) {
      _uploadingId = _photos.last.id;
      _uploadTimer = Timer(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _uploadingId = null);
      });
    }
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
    _addressController.dispose();
    _priceController.dispose();
    _surfaceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _syncDraftDetails() {
    _draft.address = _addressController.text.trim();
    _draft.price =
        ListingDraft.parsePrice(_priceController.text) ?? _draft.price;
    _draft.area = int.tryParse(_surfaceController.text.trim()) ?? _draft.area;
    _draft.description = _descriptionController.text.trim();
    _draft.photos = [
      for (final photo in _photos)
        if (photo.asset.isNotEmpty) photo.asset,
    ];
  }

  void _next() {
    if (_step == 2) {
      final price = ListingDraft.parsePrice(_priceController.text);
      final area = int.tryParse(_surfaceController.text.trim());
      if (price == null || price <= 0) {
        _showMessage('Indiquez un prix valide');
        return;
      }
      if (area == null || area <= 0) {
        _showMessage('Indiquez une surface valide');
        return;
      }
    }
    _syncDraftDetails();
    setState(() => _step = (_step + 1).clamp(0, 4));
  }

  void _previous() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step -= 1);
  }

  /// Dialogue d'abandon (maquette Stitch : « Abandonner cette annonce »),
  /// ouvert depuis le bouton d'en-tête de l'assistant.
  Future<void> _confirmAbandon() async {
    final scheme = Theme.of(context).colorScheme;
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentGoldSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accentGold.withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.edit_note,
                size: 28,
                color: AppColors.onAccentGold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Abandonner cette annonce ?',
              textAlign: TextAlign.center,
              style: AppTypography.headlineMd.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Vos modifications à l’étape ${_step + 1} sur 5 ne sont pas '
              'encore enregistrées. Sauvegardez un brouillon pour reprendre '
              'plus tard.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('abandon_save_draft'),
                onPressed: () => Navigator.of(dialogContext).pop('draft'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepGreen,
                  foregroundColor: AppColors.onDeepGreen,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                ),
                child: const Text('Enregistrer en brouillon'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const ValueKey('abandon_continue'),
                onPressed: () => Navigator.of(dialogContext).pop('stay'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.onSurface,
                  backgroundColor: AppColors.surfaceWhite,
                  side: BorderSide(color: scheme.outlineVariant),
                  minimumSize: const Size.fromHeight(48),
                  textStyle: AppTypography.labelLg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                ),
                child: const Text('Continuer'),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              key: const ValueKey('abandon_quit'),
              onPressed: () => Navigator.of(dialogContext).pop('quit'),
              style: TextButton.styleFrom(
                foregroundColor: scheme.error,
                minimumSize: const Size.fromHeight(44),
                textStyle: AppTypography.labelMd,
              ),
              child: const Text('Quitter sans enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || action == null || action == 'stay') return;
    if (action == 'draft') {
      _saveDraft();
    } else if (action == 'quit') {
      Navigator.of(context).pop();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Construit le [Listing] depuis le brouillon courant (publication
  /// comme enregistrement en brouillon). Le draft n'a pas de titre libre :
  /// titre assemblé depuis la catégorie et le quartier.
  Listing _listingFromDraft() {
    return Listing(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      title: _draft.generatedTitle,
      neighborhood: _draft.district,
      city: _draft.city,
      price: ListingDraft.parsePrice(_priceController.text) ?? _draft.price,
      imageAsset: _draft.photos.firstWhere(
        (asset) => asset.isNotEmpty,
        orElse: () => 'assets/images/property_villa.webp',
      ),
      bedrooms: _draft.bedrooms,
      bathrooms: _draft.bathrooms,
      area: _draft.area,
      kind: switch (_draft.category) {
        'Maison' => ListingKind.house,
        'Terrain' => ListingKind.land,
        'Bureau' => ListingKind.office,
        'Commerce' => ListingKind.commercial,
        _ => ListingKind.apartment,
      },
      forSale: _draft.transaction == 'Vente',
      furnished: _draft.furnished,
      description: _draft.description,
    );
  }

  void _saveDraft() {
    _syncDraftDetails();
    demoMyListings.insert(
      0,
      MyListingEntry(
        listing: _listingFromDraft(),
        title: _draft.confirmationTitle.replaceAll(' — ', ' · '),
        status: MyListingStatus.draft,
        views: 0,
        contacts: 0,
      ),
    );
    persistDemoMyListings();
    _showMessage('Brouillon enregistré');
    Navigator.of(context).pop();
  }

  void _publish() {
    if (!_certified) {
      _showMessage('Cochez la certification pour publier');
      return;
    }
    if (_photos.length < 3) {
      _showMessage('Ajoutez au moins 3 photos');
      return;
    }
    _syncDraftDetails();
    analytics.track('listing_created', {'photos': _photos.length});
    final listing = _listingFromDraft();
    demoMyListings.insert(
      0,
      MyListingEntry(
        listing: listing,
        title: _draft.confirmationTitle.replaceAll(' — ', ' · '),
        status: MyListingStatus.pending,
        views: 0,
        contacts: 0,
      ),
    );
    persistDemoMyListings();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ListingSubmittedScreen(draft: _draft),
      ),
    );
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= 20) {
      _showMessage('Limite de 20 photos atteinte');
      return;
    }
    Uint8List? bytes;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      bytes = await picked?.readAsBytes();
    } catch (_) {
      bytes = null;
    }
    if (!mounted) return;
    if (bytes != null) {
      setState(() => _photos.add(_PhotoItem(_nextPhotoId++, '', bytes: bytes)));
    }
    // Annulation/erreur : aucune photo ajoutée (pas de repli démo trompeur).
  }

  void _removePhoto(_PhotoItem item) {
    setState(() {
      _photos.remove(item);
      if (_uploadingId == item.id) _uploadingId = null;
    });
  }

  void _reorderPhoto(_PhotoItem dragged, _PhotoItem target) {
    setState(() {
      final targetIndex = _photos.indexOf(target);
      _photos.remove(dragged);
      _photos.insert(targetIndex, dragged);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleIconButton(
                        key: ValueKey(
                          _step == 0 ? 'publish_close' : 'publish_back',
                        ),
                        icon: _step == 0 ? Icons.close : Icons.arrow_back,
                        tooltip: _step == 0 ? 'Fermer' : 'Retour',
                        size: 40,
                        iconSize: 20,
                        backgroundColor: scheme.surfaceContainerHighest,
                        foregroundColor: scheme.onSurfaceVariant,
                        onPressed: _confirmAbandon,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          _titles[_step],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headlineMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        key: const ValueKey('publish_step_pill'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          '${_step + 1} / 5',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) => Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          width: constraints.maxWidth * (_step + 1) / 5,
                          height: 6,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                  AppSpacing.pageMargin,
                  AppSpacing.lg,
                ),
                child: switch (_step) {
                  0 => _buildStep1(),
                  1 => _buildStep2(),
                  2 => _buildStep3(),
                  3 => _buildStep4(),
                  _ => _buildStep5(),
                },
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    final scheme = Theme.of(context).colorScheme;
    final outlinedStyle = OutlinedButton.styleFrom(
      foregroundColor: scheme.onSurface,
      backgroundColor: AppColors.surfaceWhite,
      side: BorderSide(color: scheme.outlineVariant),
      minimumSize: const Size.fromHeight(52),
      textStyle: AppTypography.labelLg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: switch (_step) {
          0 => FilledButton(
            key: const ValueKey('publish_next'),
            onPressed: _next,
            child: const Text('Continuer'),
          ),
          4 => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: const ValueKey('publish_submit'),
                onPressed: _publish,
                child: const Text('Publier'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                key: const ValueKey('publish_save_draft'),
                onPressed: _saveDraft,
                style: outlinedStyle,
                child: const Text('Enregistrer en brouillon'),
              ),
            ],
          ),
          _ => Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('publish_previous'),
                  onPressed: _previous,
                  style: outlinedStyle,
                  child: const Text('Retour'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('publish_next'),
                  onPressed: _next,
                  child: const Text('Continuer'),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: AppTypography.labelLg.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  // --- Étape 1 : type --------------------------------------------------------

  Widget _buildStep1() {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Type de transaction'),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              for (final option in ['Location', 'Vente']) ...[
                if (option == 'Vente') const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Semantics(
                    selected: _draft.transaction == option,
                    button: true,
                    label: option,
                    child: InkWell(
                      key: ValueKey(
                        'publish_transaction_${option.toLowerCase()}',
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () => setState(() => _draft.transaction = option),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: _draft.transaction == option
                              ? scheme.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          option,
                          style: AppTypography.labelMd.copyWith(
                            color: _draft.transaction == option
                                ? scheme.onPrimary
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
        const SizedBox(height: AppSpacing.lg),
        _sectionLabel('Catégorie du bien'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: _categoryCard(_categories[0])),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _categoryCard(_categories[1])),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: _categoryCard(_categories[2])),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _categoryCard(_categories[3])),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _categoryCard(_categories[4], fullWidth: true),
      ],
    );
  }

  Widget _categoryCard((String, IconData) category, {bool fullWidth = false}) {
    final scheme = Theme.of(context).colorScheme;
    final (label, icon) = category;
    final selected = _draft.category == label;

    final content = InkWell(
      key: ValueKey('publish_category_$label'),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => setState(() => _draft.category = label),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.35)
              : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: fullWidth
            ? Row(
                children: [
                  _iconBox(icon, selected),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  _checkIcon(selected),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_iconBox(icon, selected), _checkIcon(selected)],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    label,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
      ),
    );

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: content,
    );
  }

  Widget _iconBox(IconData icon, bool selected) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(
        icon,
        size: 20,
        color: selected ? scheme.onPrimary : scheme.primary,
      ),
    );
  }

  Widget _checkIcon(bool selected) {
    final scheme = Theme.of(context).colorScheme;
    if (!selected) return const SizedBox(width: 20, height: 20);
    return Icon(Icons.check_circle, size: 20, color: scheme.primary);
  }

  // --- Étape 2 : localisation ------------------------------------------------

  Widget _buildStep2() {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Ville'),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('publish_city'),
                    initialValue: _draft.city,
                    isExpanded: true,
                    items: [
                      for (final city in {..._cities, _draft.city})
                        DropdownMenuItem(
                          value: city,
                          child: Text(
                            city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _draft.city = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Quartier'),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('publish_district'),
                    initialValue: _draft.district,
                    isExpanded: true,
                    items: [
                      for (final district in {..._districts, _draft.district})
                        DropdownMenuItem(
                          value: district,
                          child: Text(
                            district,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _draft.district = value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _fieldLabel('Adresse ou repère approximatif'),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          key: const ValueKey('publish_address'),
          controller: _addressController,
          decoration: const InputDecoration(
            hintText: 'Ex : près du carrefour, rue, repère...',
          ),
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                'Position sur la carte',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Déplacez le repère',
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const height = 176.0;
            final pinLeft = (width * _pinFraction.dx - 40).clamp(
              0.0,
              width - 80,
            );
            final pinTop = (height * _pinFraction.dy - 40).clamp(
              0.0,
              height - 80,
            );
            return GestureDetector(
              key: const ValueKey('publish_map'),
              onPanUpdate: (details) {
                setState(() {
                  _pinFraction = Offset(
                    (details.localPosition.dx / width).clamp(0.06, 0.94),
                    (details.localPosition.dy / height).clamp(0.1, 0.9),
                  );
                });
              },
              child: Container(
                height: height,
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
                    Positioned(
                      left: pinLeft,
                      top: pinTop,
                      child: SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_draft.hideAddress)
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.deepGreen.withValues(
                                    alpha: 0.2,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.deepGreen,
                                    width: 2,
                                  ),
                                ),
                              ),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppColors.deepGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on,
                                size: 20,
                                color: AppColors.onDeepGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Masquer l’adresse exacte',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Seule la zone du quartier sera visible avant le '
                      'rendez-vous.',
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _WizardSwitch(
                key: const ValueKey('publish_hide_address'),
                value: _draft.hideAddress,
                onChanged: (value) =>
                    setState(() => _draft.hideAddress = value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: AppTypography.labelMd.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  // --- Étape 3 : détails -----------------------------------------------------

  Widget _buildStep3() {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Prix'),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('publish_price'),
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      suffixText: 'FCFA',
                      suffixStyle: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Surface'),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    key: const ValueKey('publish_surface'),
                    controller: _surfaceController,
                    keyboardType: TextInputType.number,
                    style: AppTypography.labelLg.copyWith(
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      suffixText: 'm²',
                      suffixStyle: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              _stepperRow(
                icon: Icons.bed_outlined,
                label: 'Chambres',
                value: _draft.bedrooms,
                decKey: const ValueKey('publish_beds_dec'),
                incKey: const ValueKey('publish_beds_inc'),
                onChanged: (value) => setState(() => _draft.bedrooms = value),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              _stepperRow(
                icon: Icons.bathtub_outlined,
                label: 'Salles de bain',
                value: _draft.bathrooms,
                decKey: const ValueKey('publish_baths_dec'),
                incKey: const ValueKey('publish_baths_inc'),
                onChanged: (value) => setState(() => _draft.bathrooms = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(Icons.chair_outlined, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Meublé',
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              _WizardSwitch(
                key: const ValueKey('publish_furnished'),
                value: _draft.furnished,
                onChanged: (value) => setState(() => _draft.furnished = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _fieldLabel('Description'),
            Text(
              '${_descriptionController.text.length} / 800',
              key: const ValueKey('publish_description_counter'),
              style: AppTypography.labelSm.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          key: const ValueKey('publish_description'),
          controller: _descriptionController,
          maxLines: 4,
          maxLength: 800,
          buildCounter:
              (
                context, {
                required currentLength,
                required maxLength,
                required isFocused,
              }) => const SizedBox.shrink(),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText:
                'Décrivez les atouts du bien, le voisinage, les équipements...',
          ),
          style: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
        ),
      ],
    );
  }

  Widget _stepperRow({
    required IconData icon,
    required String label,
    required int value,
    required Key decKey,
    required Key incKey,
    required ValueChanged<int> onChanged,
  }) {
    final scheme = Theme.of(context).colorScheme;

    Widget roundButton(
      Key key,
      IconData buttonIcon,
      VoidCallback onTap, {
      required bool filled,
    }) {
      return Material(
        color: filled ? scheme.primaryContainer : scheme.surface,
        shape: const CircleBorder(),
        child: InkWell(
          key: key,
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: filled ? null : Border.all(color: scheme.outlineVariant),
            ),
            child: Icon(
              buttonIcon,
              size: 16,
              color: filled ? scheme.primary : scheme.onSurface,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(color: scheme.onSurface),
            ),
          ),
          roundButton(
            decKey,
            Icons.remove,
            () => onChanged((value - 1).clamp(0, 20)),
            filled: false,
          ),
          SizedBox(
            width: 24,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.labelLg.copyWith(
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          roundButton(
            incKey,
            Icons.add,
            () => onChanged((value + 1).clamp(0, 20)),
            filled: true,
          ),
        ],
      ),
    );
  }

  // --- Étape 4 : photos --------------------------------------------------------

  Widget _buildStep4() {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(
                    Icons.drag_indicator,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      'Maintenez pour réorganiser',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              key: const ValueKey('publish_photo_counter'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '${_photos.length} / 20',
                style: AppTypography.labelSm.copyWith(
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          key: const ValueKey('publish_photos_grid'),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            mainAxisExtent: 128,
          ),
          itemCount: _photos.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, i) => _photoTile(_photos[i], isCover: i == 0),
        ),
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            key: const ValueKey('publish_add_photo'),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: _addPhoto,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: scheme.outline, width: 2),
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
                    child: Icon(
                      Icons.add_a_photo_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ajouter des photos',
                          style: AppTypography.labelMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          'Appareil photo ou galerie',
                          style: AppTypography.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.photo_library_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: AppColors.deepGreen.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lumière, angles, netteté',
                      style: AppTypography.labelMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Privilégiez la lumière naturelle du jour, cadrez '
                      'chaque pièce dans sa largeur et évitez les photos '
                      'floues.',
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
      ],
    );
  }

  Widget _photoTile(_PhotoItem item, {required bool isCover}) {
    final scheme = Theme.of(context).colorScheme;
    final uploading = item.id == _uploadingId;

    final tile = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isCover ? scheme.primary : scheme.outlineVariant,
          width: isCover ? 2 : 1,
        ),
        color: scheme.surfaceContainerHighest,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          item.bytes != null
              ? Image.memory(item.bytes!, fit: BoxFit.cover)
              : PropertyImage(asset: item.asset, cacheWidth: 420),
          if (isCover)
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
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
                      Icons.star,
                      size: 14,
                      color: AppColors.accentGold,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Couverture',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onDeepGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (uploading)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: AppColors.darkSurface.withValues(alpha: 0.8),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Envoi...',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onDeepGreen,
                          ),
                        ),
                        Text(
                          '78%',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onDeepGreen,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      child: const LinearProgressIndicator(
                        value: 0.78,
                        minHeight: 4,
                        backgroundColor: AppColors.deepGreenTrack,
                        valueColor: AlwaysStoppedAnimation(
                          AppColors.deepGreenSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: AppColors.darkSurface.withValues(alpha: 0.75),
              shape: const CircleBorder(),
              child: InkWell(
                key: ValueKey('publish_photo_delete_${item.id}'),
                customBorder: const CircleBorder(),
                onTap: () => _removePhoto(item),
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: AppColors.onDeepGreen,
                    semanticLabel: 'Supprimer la photo',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return DragTarget<_PhotoItem>(
      onWillAcceptWithDetails: (details) => details.data.id != item.id,
      onAcceptWithDetails: (details) => _reorderPhoto(details.data, item),
      builder: (context, candidate, _) => LongPressDraggable<_PhotoItem>(
        data: item,
        feedback: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 160,
            height: 128,
            child: item.bytes != null
                ? Image.memory(
                    item.bytes!,
                    fit: BoxFit.cover,
                    width: 160,
                    height: 128,
                  )
                : PropertyImage(asset: item.asset, cacheWidth: 320),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: tile),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: candidate.isNotEmpty
                ? Border.all(color: AppColors.accentGold, width: 2)
                : null,
          ),
          child: tile,
        ),
      ),
    );
  }

  // --- Étape 5 : récapitulatif -------------------------------------------------

  Widget _buildStep5() {
    final scheme = Theme.of(context).colorScheme;
    final metaParts = <String>[
      _draft.city,
      '${_draft.area} m²',
      '${_draft.bedrooms} ch.',
      '${_draft.bathrooms} sdb',
      if (_draft.furnished) 'Meublé',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 144,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PropertyImage(
                      asset: _photos.isNotEmpty
                          ? _photos.first.asset
                          : _photoCycle.first,
                      cacheWidth: 780,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.deepGreen,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          '${_draft.transaction} · ${_draft.category}',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onDeepGreen,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _draft.priceWithPeriodLabel,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _draft.generatedTitle,
                      style: AppTypography.labelLg.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      metaParts.join(' · '),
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
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              _summaryRow(
                label: 'Type de bien',
                value: '${_draft.transaction} · ${_draft.category}',
                step: 0,
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              _summaryRow(
                label: 'Localisation',
                value: '${_draft.city}, ${_draft.district}',
                step: 1,
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              _summaryRow(
                label: 'Détails & prix',
                value:
                    '${ListingDraft.formatPrice(_draft.price)} FCFA · '
                    '${_draft.area} m² · ${_draft.bedrooms} ch.',
                step: 2,
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              _summaryRow(
                label: 'Photos',
                value: _photos.length == 1
                    ? '1 photo ajoutée'
                    : '${_photos.length} photos ajoutées',
                step: 3,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Material(
          color: scheme.primaryContainer.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            key: const ValueKey('publish_certify'),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => setState(() => _certified = !_certified),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: AppColors.deepGreen.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: _certified
                          ? AppColors.deepGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: _certified
                            ? AppColors.deepGreen
                            : scheme.outline,
                      ),
                    ),
                    child: _certified
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: AppColors.onDeepGreen,
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Je certifie que les informations et photos de cette '
                      'annonce sont exactes et conformes aux règles de '
                      'MI CASA.',
                      style: AppTypography.bodyMd.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow({
    required String label,
    required String value,
    required int step,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSm.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd.copyWith(
                    color: scheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          TextButton(
            key: ValueKey('publish_edit_step_$step'),
            onPressed: () => setState(() => _step = step),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Modifier',
              style: AppTypography.labelMd.copyWith(color: scheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interrupteur du design system (48 × 28, vert quand actif).
class _WizardSwitch extends StatelessWidget {
  const _WizardSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      toggled: value,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(4),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? AppColors.deepGreen : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: AppColors.surfaceWhite,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

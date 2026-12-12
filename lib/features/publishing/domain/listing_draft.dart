import '../../../core/models/listing.dart';

/// Brouillon d'annonce construit par l'assistant de publication.
///
/// Les valeurs par défaut reproduisent l'annonce des maquettes Stitch
/// (villa à La Sablière) ; en production, elles seront remplacées par la
/// saisie réelle puis par Supabase.
class ListingDraft {
  ListingDraft({
    this.transaction = 'Location',
    this.category = 'Maison',
    this.city = 'Libreville',
    this.district = 'La Sablière',
    this.address = 'Boulevard du Bord de Mer, près de l’entrée Sablière',
    this.hideAddress = true,
    this.price = 1450000,
    this.area = 280,
    this.bedrooms = 4,
    this.bathrooms = 3,
    this.furnished = true,
    this.description =
        'Villa lumineuse avec jardin arboré, piscine privée et groupe '
        'électrogène à La Sablière.',
    List<String>? photos,
  }) : photos =
           photos ??
           const [
             'assets/images/property_villa.webp',
             'assets/images/property_apartment.webp',
             'assets/images/property_duplex.webp',
             'assets/images/property_office.webp',
           ];

  /// Brouillon pré-rempli depuis une annonce existante (édition) :
  /// transaction, catégorie du wizard, localisation, prix, surface,
  /// pièces, meublé et description sont repris du [Listing].
  factory ListingDraft.fromListing(Listing listing) {
    return ListingDraft(
      transaction: listing.forSale ? 'Vente' : 'Location',
      category: switch (listing.kind) {
        ListingKind.house || ListingKind.villa => 'Maison',
        ListingKind.land => 'Terrain',
        ListingKind.office => 'Bureau',
        ListingKind.commercial => 'Commerce',
        ListingKind.apartment => 'Appartement',
      },
      city: listing.city,
      district: listing.neighborhood == 'Sablière'
          ? 'La Sablière'
          : listing.neighborhood,
      price: listing.price,
      area: listing.area ?? 0,
      bedrooms: listing.bedrooms ?? 0,
      bathrooms: listing.bathrooms ?? 0,
      furnished: listing.furnished,
      description: listing.description,
      // La couverture de l'annonce en premier, complétée par les photos
      // démo restantes (l'assistant en démarre toujours plusieurs).
      photos: listing.imageAsset.isEmpty
          ? null
          : [
              listing.imageAsset,
              for (final asset in const [
                'assets/images/property_villa.webp',
                'assets/images/property_apartment.webp',
                'assets/images/property_duplex.webp',
                'assets/images/property_office.webp',
              ])
                if (asset != listing.imageAsset) asset,
            ],
    );
  }

  String transaction;
  String category;
  String city;
  String district;
  String address;
  bool hideAddress;
  int price;
  int area;
  int bedrooms;
  int bathrooms;
  bool furnished;
  String description;
  List<String> photos;

  bool get isRental => transaction == 'Location';

  /// « 1 450 000 FCFA » (sans suffixe mensuel).
  String get priceLabel => '${formatPrice(price)} FCFA';

  /// « 1 450 000 FCFA / mois » en location.
  String get priceWithPeriodLabel =>
      isRental ? '$priceLabel / mois' : priceLabel;

  /// Titre généré de l'aperçu : « Villa lumineuse à La Sablière ».
  String get generatedTitle {
    final base = switch (category) {
      'Maison' => 'Villa lumineuse',
      'Appartement' => 'Appartement lumineux',
      'Terrain' => 'Terrain constructible',
      'Bureau' => 'Espace de bureau',
      'Commerce' => 'Local commercial',
      _ => category,
    };
    return '$base à $district';
  }

  /// Titre court de la confirmation : « Villa contemporaine — La Sablière ».
  String get confirmationTitle {
    final base = switch (category) {
      'Maison' => 'Villa contemporaine',
      'Appartement' => 'Appartement',
      'Terrain' => 'Terrain',
      'Bureau' => 'Plateau de bureau',
      'Commerce' => 'Local commercial',
      _ => category,
    };
    return '$base — $district';
  }

  /// « 1 450 000 » avec séparateurs de milliers.
  static String formatPrice(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Parse un montant saisi (« 1 450 000 » → 1450000), null si invalide.
  static int? parsePrice(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}

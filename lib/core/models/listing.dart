/// Type de bien et mise en avant éditoriale.
enum ListingBadge { none, premium, verified }

/// Catégorie fonctionnelle du bien (filtres de recherche).
enum ListingKind { apartment, villa, house, land, office, commercial }

/// Annonce immobilière, modèle partagé par la recherche, les favoris et
/// (à terme) le détail d'annonce branché sur Supabase.
class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.neighborhood,
    required this.city,
    required this.price,
    required this.imageAsset,
    this.bedrooms,
    this.bathrooms,
    this.area,
    this.badge = ListingBadge.none,
    this.shortTitle,
    this.shortLocation,
    this.rented = false,
    this.kind = ListingKind.apartment,
    this.forSale = false,
    this.furnished = false,
    this.sold = false,
    this.description = '',
  });

  final String id;
  final String title;

  /// Titre court des cartes compactes (favoris), quand il diffère du titre
  /// complet des résultats de recherche. Ex. « Villa La Sablière ».
  final String? shortTitle;

  /// Localisation courte des favoris. Ex. « Libreville ».
  final String? shortLocation;

  /// Quartier (ex. « Sablière »).
  final String neighborhood;

  /// Ville ou commune (ex. « Libreville », « Akanda »).
  final String city;

  /// Loyer / prix de vente en FCFA, sans décimales.
  final int price;

  final String imageAsset;
  final int? bedrooms;
  final int? bathrooms;
  final int? area;
  final ListingBadge badge;

  /// Bien déjà loué : le détail affiche la variante « Loué »
  /// (maquette Stitch « Détail du bien — Loué »).
  final bool rented;

  /// Catégorie du bien pour les filtres (défaut : appartement).
  final ListingKind kind;

  /// Bien à vendre plutôt qu'à louer (filtre transaction « Vente »).
  final bool forSale;

  /// Bien meublé (filtre « Meublé uniquement », caractéristique du détail).
  final bool furnished;

  /// Bien déjà vendu par le vendeur (« Marquer comme vendu »).
  final bool sold;

  /// Description libre (recherche plein texte + détail).
  final String description;

  Listing copyWith({
    String? id,
    String? title,
    String? neighborhood,
    String? city,
    int? price,
    String? imageAsset,
    int? bedrooms,
    int? bathrooms,
    int? area,
    ListingBadge? badge,
    String? shortTitle,
    String? shortLocation,
    bool? rented,
    ListingKind? kind,
    bool? forSale,
    bool? furnished,
    bool? sold,
    String? description,
  }) {
    return Listing(
      id: id ?? this.id,
      title: title ?? this.title,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      price: price ?? this.price,
      imageAsset: imageAsset ?? this.imageAsset,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      area: area ?? this.area,
      badge: badge ?? this.badge,
      shortTitle: shortTitle ?? this.shortTitle,
      shortLocation: shortLocation ?? this.shortLocation,
      rented: rented ?? this.rented,
      kind: kind ?? this.kind,
      forSale: forSale ?? this.forSale,
      furnished: furnished ?? this.furnished,
      sold: sold ?? this.sold,
      description: description ?? this.description,
    );
  }

  /// « Sablière, Libreville » — utilisé sur les cartes de résultats.
  String get fullLocation => '$neighborhood, $city';

  /// Quartier affiché sur les cartes compactes des favoris.
  String get zoneLabel => shortLocation ?? neighborhood;

  /// Titre affiché sur les cartes compactes des favoris.
  String get compactTitle => shortTitle ?? title;

  String get favoriteSubtitle {
    if (bedrooms != null) return '$zoneLabel · $bedrooms ch.';
    if (area != null) return '$zoneLabel · $area m²';
    return zoneLabel;
  }

  /// « 1 450 000 FCFA » avec séparateurs de milliers.
  String get priceLabel => '${_formatPrice(price)} FCFA';

  /// « 1 450 000 FCFA / mois » pour la location.
  String get monthlyPriceLabel => '$priceLabel / mois';

  /// Prix adapté à la transaction : total « … FCFA » si le bien est à
  /// vendre ([forSale]), « … FCFA / mois » si le bien est à louer.
  String get displayPriceLabel => forSale ? priceLabel : monthlyPriceLabel;

  /// Nom court utilisé côté vendeur (« Villa contemporaine · La Sablière »).
  String get sellerTitle {
    switch (id) {
      case 'villa-sabliere':
        return 'Villa contemporaine';
      case 'appartement-batterie-iv':
        return 'Appartement vue mer';
      case 'duplex-angondje':
        return 'Duplex familial';
      case 'bureau-centre-ville':
        return 'Plateau de bureau';
      default:
        return title;
    }
  }

  String get sellerLine => '$sellerTitle · $neighborhood';

  static String _formatPrice(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

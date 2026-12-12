import '../../../core/models/listing.dart';

/// Critères de filtre actifs, produits par l'écran Filtres et appliqués
/// par la recherche et la carte (même prédicat des deux côtés).
class FilterCriteria {
  const FilterCriteria({
    required this.transaction,
    required this.types,
    required this.city,
    required this.neighborhoods,
    this.minPrice,
    this.maxPrice,
    this.minBedrooms,
    this.furnishedOnly = false,
  });

  /// « Location » ou « Vente ».
  final String transaction;

  /// Libellés FR des types sélectionnés (Appartement, Villa, …).
  final Set<String> types;
  final String city;
  final Set<String> neighborhoods;
  final int? minPrice;
  final int? maxPrice;
  final int? minBedrooms;
  final bool furnishedOnly;
}

/// Libellé FR d'un type de bien, tel qu'utilisé dans les filtres.
String listingKindLabel(ListingKind kind) => switch (kind) {
  ListingKind.apartment => 'Appartement',
  ListingKind.villa => 'Villa',
  ListingKind.house => 'Maison',
  ListingKind.land => 'Terrain',
  ListingKind.office => 'Bureau',
  ListingKind.commercial => 'Commerce',
};

/// Vrai si [listing] respecte tous les critères actifs.
bool listingMatchesFilters(Listing listing, FilterCriteria f) {
  if (f.transaction == 'Location' && listing.forSale) return false;
  if (f.transaction == 'Vente' && !listing.forSale) return false;
  if (f.types.isNotEmpty &&
      !f.types.contains(listingKindLabel(listing.kind))) {
    return false;
  }
  if (listing.city != f.city) return false;
  if (f.neighborhoods.isNotEmpty &&
      !f.neighborhoods.contains(listing.neighborhood)) {
    return false;
  }
  if (f.minPrice != null && listing.price < f.minPrice!) return false;
  if (f.maxPrice != null && listing.price > f.maxPrice!) return false;
  if (f.minBedrooms != null && (listing.bedrooms ?? 0) < f.minBedrooms!) {
    return false;
  }
  if (f.furnishedOnly && !listing.furnished) return false;
  return true;
}

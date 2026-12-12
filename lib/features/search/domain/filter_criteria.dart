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

/// Nombre de critères réellement actifs dans [c] (badge des écrans Filtres).
int activeFilterCount(FilterCriteria c) {
  var count = 0;
  if (c.transaction != 'Location') count++;
  if (c.types.isNotEmpty &&
      !ListingKind.values.every(
        (kind) => c.types.contains(listingKindLabel(kind)),
      )) {
    count++;
  }
  if (c.city.isNotEmpty) count++;
  count += c.neighborhoods.length;
  if (c.minPrice != null) count++;
  if (c.maxPrice != null) count++;
  if (c.minBedrooms != null) count++;
  if (c.furnishedOnly) count++;
  return count;
}

const _diacriticReplacements = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'ç': 'c',
  'ñ': 'n',
  'æ': 'ae',
  'œ': 'oe',
  'ß': 'ss',
  '’': "'",
  '‘': "'",
};

/// Normalise un texte pour la recherche : minuscules, suppression des
/// diacritiques (« Sablière » → « sabliere ») et des marques combinantes,
/// apostrophes typographiques ramenées à « ' ». Les espaces de bord sont
/// retirés.
String normalizeSearchText(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    // Marques combinantes (U+0300–U+036F) : supprimées.
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    final char = String.fromCharCode(rune);
    buffer.write(_diacriticReplacements[char] ?? char);
  }
  return buffer.toString().trim();
}

/// Vrai si [listing] respecte tous les critères actifs.
bool listingMatchesFilters(Listing listing, FilterCriteria f) {
  if (f.transaction == 'Location' && listing.forSale) return false;
  if (f.transaction == 'Vente' && !listing.forSale) return false;
  if (f.types.isNotEmpty && !f.types.contains(listingKindLabel(listing.kind))) {
    return false;
  }
  // Ville vide = toutes les villes.
  if (f.city.isNotEmpty &&
      normalizeSearchText(listing.city) != normalizeSearchText(f.city)) {
    return false;
  }
  if (f.neighborhoods.isNotEmpty &&
      !f.neighborhoods.any(
        (neighborhood) =>
            normalizeSearchText(neighborhood) ==
            normalizeSearchText(listing.neighborhood),
      )) {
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

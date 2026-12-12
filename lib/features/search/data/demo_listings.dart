import '../../../core/models/listing.dart';

/// Jeu de démonstration partagé par la recherche et les favoris, en attendant
/// les données Supabase. Les images sont les illustrations Stitch optimisées.
const demoListings = [
  Listing(
    id: 'villa-sabliere',
    title: 'Villa contemporaine avec piscine',
    neighborhood: 'Sablière',
    city: 'Libreville',
    price: 1450000,
    imageAsset: 'assets/images/property_villa.webp',
    bedrooms: 4,
    bathrooms: 3,
    area: 320,
    badge: ListingBadge.premium,
    kind: ListingKind.villa,
    furnished: true,
    description:
        'Située dans un secteur résidentiel calme de la Sablière, cette '
        'villa lumineuse offre un vaste séjour ouvrant sur une terrasse '
        'avec piscine, une cuisine équipée et un groupe électrogène.',
    shortTitle: 'Villa La Sablière',
    shortLocation: 'Libreville',
  ),
  Listing(
    id: 'appartement-batterie-iv',
    title: 'Appartement vue mer panoramique',
    neighborhood: 'Batterie IV',
    city: 'Libreville',
    price: 680000,
    imageAsset: 'assets/images/property_apartment.webp',
    bedrooms: 3,
    bathrooms: 2,
    area: 145,
    badge: ListingBadge.premium,
    kind: ListingKind.apartment,
    furnished: true,
    description:
        'Appartement lumineux avec une vue panoramique sur la mer, à '
        'deux pas des commerces de Batterie IV. Séjour ouvert sur un '
        'balcon, cuisine équipée et climatisation dans toutes les '
        'chambres.',
    shortTitle: 'Appartement vue mer',
    shortLocation: 'Batterie IV',
  ),
  Listing(
    id: 'duplex-angondje',
    title: 'Duplex familial sécurisé',
    neighborhood: 'Angondjé',
    city: 'Akanda',
    price: 520000,
    imageAsset: 'assets/images/property_duplex.webp',
    bedrooms: 3,
    bathrooms: 2,
    area: 190,
    badge: ListingBadge.verified,
    kind: ListingKind.house,
    furnished: true,
    description:
        'Duplex familial sécurisé à Angondjé, avec jardin privatif et '
        'espaces de vie généreux pour toute la famille.',
    shortTitle: 'Duplex Angondjé',
    shortLocation: 'Akanda',
  ),
  Listing(
    id: 'bureau-centre-ville',
    title: 'Plateau de bureau lumineux',
    neighborhood: 'Centre-ville',
    city: 'Libreville',
    price: 950000,
    imageAsset: 'assets/images/property_office.webp',
    area: 180,
    badge: ListingBadge.verified,
    kind: ListingKind.office,
    description:
        'Plateau de bureau lumineux au cœur du Centre-ville, idéal pour '
        'une équipe en croissance, avec accès facile aux services et '
        'aux transports.',
    shortTitle: 'Plateau de bureau',
    shortLocation: 'Centre-ville',
  ),
];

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
    rented: true,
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
  Listing(
    id: 'appartement-balise-port-gentil',
    title: 'Appartement lumineux à Balise',
    neighborhood: 'Balise',
    city: 'Port-Gentil',
    price: 650000,
    imageAsset: 'assets/images/property_apartment.webp',
    bedrooms: 3,
    bathrooms: 2,
    area: 120,
    badge: ListingBadge.verified,
    kind: ListingKind.apartment,
    furnished: true,
    description:
        'Appartement lumineux dans le quartier de Balise à Port-Gentil, '
        'proche des commerces et de la plage. Séjour ouvert, cuisine '
        'équipée et climatisation.',
    shortTitle: 'Appartement Balise',
    shortLocation: 'Port-Gentil',
  ),
  Listing(
    id: 'maison-alenakiri-owendo',
    title: 'Maison familiale avec jardin clos',
    neighborhood: 'Alénakiri',
    city: 'Owendo',
    price: 450000,
    imageAsset: 'assets/images/property_duplex.webp',
    bedrooms: 3,
    bathrooms: 2,
    area: 160,
    kind: ListingKind.house,
    description:
        'Maison familiale à Alénakiri à Owendo, avec jardin clos et '
        'cour pour garer les véhicules. Au calme, proche des axes '
        'vers Libreville.',
    shortTitle: 'Maison Alénakiri',
    shortLocation: 'Owendo',
  ),
  Listing(
    id: 'villa-mvengue-franceville',
    title: 'Villa moderne à vendre avec jardin',
    neighborhood: 'Mvengué',
    city: 'Franceville',
    price: 125000000,
    imageAsset: 'assets/images/property_villa.webp',
    bedrooms: 4,
    bathrooms: 3,
    area: 240,
    badge: ListingBadge.premium,
    kind: ListingKind.villa,
    forSale: true,
    description:
        'Villa moderne à vendre à Mvengué, à Franceville : grand '
        'séjour, suite parentale, jardin arboré et terrasse. Titre '
        'foncier en règle.',
    shortTitle: 'Villa Mvengué',
    shortLocation: 'Franceville',
  ),
  Listing(
    id: 'terrain-port-owendo',
    title: 'Terrain constructible titré à vendre',
    neighborhood: 'Port d’Owendo',
    city: 'Owendo',
    price: 48000000,
    imageAsset: 'assets/images/property_villa.webp',
    area: 1200,
    badge: ListingBadge.verified,
    kind: ListingKind.land,
    forSale: true,
    sold: true,
    description:
        'Terrain plat et titré de 1 200 m² à vendre près du Port '
        'd’Owendo, avec accès routier et réseaux à proximité. Idéal '
        'pour un projet familial ou logistique.',
    shortTitle: 'Terrain Port d’Owendo',
    shortLocation: 'Owendo',
  ),
  Listing(
    id: 'commerce-mandji-port-gentil',
    title: 'Local commercial en plein centre',
    neighborhood: 'Mandji',
    city: 'Port-Gentil',
    price: 850000,
    imageAsset: 'assets/images/property_office.webp',
    area: 85,
    badge: ListingBadge.premium,
    kind: ListingKind.commercial,
    description:
        'Local commercial avec vitrine à Mandji, au cœur de '
        'Port-Gentil : fort passage piéton, idéal pour une boutique '
        'ou un service de proximité.',
    shortTitle: 'Local commercial Mandji',
    shortLocation: 'Port-Gentil',
  ),
  Listing(
    id: 'appartement-lambarene-centre',
    title: 'Appartement proche du fleuve Ogooué',
    neighborhood: 'Centre-ville',
    city: 'Lambaréné',
    price: 300000,
    imageAsset: 'assets/images/property_apartment.webp',
    bedrooms: 2,
    bathrooms: 1,
    area: 75,
    kind: ListingKind.apartment,
    furnished: true,
    description:
        'Appartement simple et lumineux au centre de Lambaréné, à '
        'deux pas du fleuve Ogooué et des services. Parfait pour un '
        'pied-à-terre.',
    shortTitle: 'Appartement centre-ville',
    shortLocation: 'Lambaréné',
  ),
];

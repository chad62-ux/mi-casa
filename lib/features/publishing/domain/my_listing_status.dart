/// Statut d'une annonce dans l'espace vendeur (« Mes annonces »).
enum MyListingStatus {
  published('Publiée'),
  pending('En attente'),
  draft('Brouillon'),
  archived('Archivée'),
  refused('Refusée'),
  rented('Louée'),
  sold('Vendu');

  const MyListingStatus(this.label);

  final String label;
}

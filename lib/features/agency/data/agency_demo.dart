/// Données de démonstration de l'agence « Estuaire Immobilier ».
///
/// Remplacées par Supabase (table `agencies` / `agency_members`) lorsque le
/// backend sera branché.
class AgencyMember {
  const AgencyMember({
    required this.name,
    required this.initials,
    required this.role,
    required this.status,
    required this.city,
  });

  final String name;
  final String initials;
  final String role;
  final String status;
  final String city;

  bool get isAdmin => role == 'Admin';
  bool get isPending => status == 'Invitation en attente';
}

String demoAgencyName = 'Estuaire Immobilier';
const demoAgencyInitials = 'EI';
String demoAgencyDescription =
    'Agence spécialisée dans la location et la vente de villas, appartements '
    'et bureaux à Libreville et Akanda.';
String demoAgencyCity = 'Libreville, Gabon';
String demoAgencyPhone = '+241 01 74 28 90';
String demoAgencyEmail = 'contact@estuaire-immo.ga';
String? demoAgencyLogoName;

final demoAgencyMembers = [
  AgencyMember(
    name: 'Nadia Obiang',
    initials: 'NO',
    role: 'Admin',
    status: 'Actif',
    city: 'Libreville',
  ),
  AgencyMember(
    name: 'Marc Nzoghe',
    initials: 'MN',
    role: 'Agent',
    status: 'Actif',
    city: 'Akanda',
  ),
  AgencyMember(
    name: 'Clarisse Mba',
    initials: 'CM',
    role: 'Agent',
    status: 'Actif',
    city: 'Port-Gentil',
  ),
  AgencyMember(
    name: 'Kévin Ondo',
    initials: 'KO',
    role: 'Agent',
    status: 'Invitation en attente',
    city: 'Libreville',
  ),
];

class PendingInvitation {
  const PendingInvitation({
    required this.contact,
    required this.role,
    required this.age,
  });

  final String contact;
  final String role;
  final String age;
}

final demoPendingInvitations = [
  PendingInvitation(
    contact: 'kevin.ondo@estuaire-immo.ga',
    role: 'Agent',
    age: 'Envoyée il y a 2 j',
  ),
  PendingInvitation(
    contact: '+241 066 18 42 05',
    role: 'Agent',
    age: 'Envoyée il y a 5 j',
  ),
];

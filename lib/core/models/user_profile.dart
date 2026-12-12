import 'dart:typed_data';

/// Profil utilisateur minimal, partagé entre les écrans en attendant
/// l'authentification Supabase.
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.city,
    this.phone,
    this.agencyName,
    this.avatarAsset,
    this.bio = '',
    this.role = 'client',
    this.avatarBytes,
  });

  /// Profil de démonstration utilisé quand aucun parcours d'inscription
  /// n'a encore fourni de données (accès direct, mode visiteur, tests).
  /// Nadia Obiang est le persona agence des maquettes Stitch.
  static const demo = UserProfile(
    fullName: 'Nadia Obiang',
    city: 'Libreville',
    phone: '+241 077 45 12 89',
    agencyName: 'Estuaire Immo',
    avatarAsset: 'assets/images/avatar_nadia.webp',
    bio:
        'Conseillère immobilière à Libreville. Villas et appartements '
        'de standing à La Sablière et Batterie IV.',
    role: 'agent',
  );

  final String fullName;
  final String city;
  final String? phone;
  final String? agencyName;
  final String? avatarAsset;

  /// Bio affichée sur le profil public (modifiable dans l'édition).
  final String bio;

  /// Rôle principal : client, agent, agence, admin (quotas par rôle).
  final String role;

  /// Avatar réellement sélectionné dans la galerie, sinon [avatarAsset].
  final Uint8List? avatarBytes;

  /// Ligne de contact du profil : « +241 … · Libreville ».
  String get contactLine => [if (phone != null) phone!, city].join(' · ');

  UserProfile copyWith({
    String? fullName,
    String? city,
    String? phone,
    String? agencyName,
    String? avatarAsset,
    String? bio,
    String? role,
    Uint8List? avatarBytes,
  }) => UserProfile(
    fullName: fullName ?? this.fullName,
    city: city ?? this.city,
    phone: phone ?? this.phone,
    agencyName: agencyName ?? this.agencyName,
    avatarAsset: avatarAsset ?? this.avatarAsset,
    bio: bio ?? this.bio,
    role: role ?? this.role,
    avatarBytes: avatarBytes ?? this.avatarBytes,
  );

  /// Initiales affichées dans l'avatar (« Marc Kouassi » → « MK »).
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      final word = words.first;
      return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
    }
    return (words.first.substring(0, 1) + words.last.substring(0, 1))
        .toUpperCase();
  }
}

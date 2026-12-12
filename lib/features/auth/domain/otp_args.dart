/// Paramètres transmis à l'écran de vérification OTP.
class OtpArgs {
  const OtpArgs({required this.phoneNumber, required this.isSignup, this.role});

  final String phoneNumber;

  /// Rôle choisi à l'inscription (client/agent/agency), transmis au profil.
  final String? role;

  /// `true` après une inscription (le code mène à la création du profil),
  /// `false` après une connexion (le code mène à l'accueil).
  final bool isSignup;
}

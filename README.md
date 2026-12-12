# MI CASA — Application mobile

Marketplace immobilière gabonaise : acheter, louer ou publier un bien en
confiance à Libreville, Port-Gentil, Franceville et Oyem.

Application Flutter (Android d'abord), maquettes issues du projet Stitch
« MI CASA Mobile Splash Screen », backend Supabase prévu.

## État actuel

Parcours d'entrée complet et fonctionnel en démonstration — ainsi que les
écrans mobiles restants des maquettes Stitch (partage, facture, conditions,
formule, refresh, actions de messages, autorisations photos, centre de
notifications, version non supportée, toasts ; voir le tableau ci-dessous) :

| Écran | Route | État |
|---|---|---|
| Splash | `/splash` | ✅ |
| Onboarding 3 slides | `/onboarding` | ✅ |
| Bienvenue | `/welcome` | ✅ |
| Choix du profil | `/profile` | ✅ |
| Connexion e-mail / SMS | `/login` | ✅ (UI) |
| Inscription téléphone | `/signup` | ✅ (UI) |
| Vérification OTP | `/otp` | ✅ (UI) |
| Configuration du profil | `/profile-setup` | ✅ |
| Accueil + navigation 5 onglets | `/home` | ✅ |
| Recherche (résultats, tri, favoris) | onglet | ✅ (démo) |
| Filtres de recherche | poussé depuis la recherche | ✅ (UI) |
| Carte des biens (pastilles + carrousel) | bouton « Carte » | ✅ (démo) |
| Détail du bien | poussé depuis accueil/recherche/favoris/carte | ✅ (démo) |
| Détail du bien — Loué (badge, similaires, Appeler/Message) | Paramètres (démo) → « Bien loué » | ✅ (démo) |
| Galerie photos plein écran | tap sur une photo du détail | ✅ |
| Mes favoris (grille, tout effacer, état vide) | onglet | ✅ (démo) |
| Messages (liste des conversations) | onglet | ✅ (UI démo) |
| Discussion avec un annonceur | tap sur une conversation / « Contacter » | ✅ (démo) |
| Profil (compte, agence, déconnexion) | onglet | ✅ (UI démo) |
| Profil public d'agence | détail (« Voir le profil ») / Profil (« Mon agence ») | ✅ (démo) |
| Sélection de ville | pastille ville de l'accueil | ✅ (UI) |
| Contacter l'agent (message, WhatsApp, appel) | bouton « Contacter » du détail | ✅ (UI) |
| Mes annonces (statuts, refus, FAB) | Profil → « Mes annonces » | ✅ (démo) |
| Nouvelle annonce (assistant 5 étapes) | Mes annonces → « Nouvelle annonce » | ✅ (démo) |
| Confirmation de publication | « Publier » de l'étape 5 | ✅ |
| Paramètres (hub) | Profil → « Paramètres » | ✅ |
| Sécurité (mot de passe, sessions) | Paramètres → « Sécurité » | ✅ |
| Préférences de notifications | Paramètres → « Notifications » | ✅ |
| Éditer le profil | Profil → « Éditer le profil » | ✅ |
| Aide et support (FAQ accordéon) | Profil / Paramètres → « Aide » | ✅ |
| Informations légales (3 onglets) | Paramètres / À propos | ✅ |
| À propos | Paramètres → « À propos » | ✅ |
| Supprimer mon compte | Paramètres / Sécurité | ✅ |
| Utilisateurs bloqués | Paramètres → « Utilisateurs bloqués » | ✅ |
| Aperçu de l'annonce (propriétaire) | Mes annonces → carte Brouillon | ✅ |
| Booster mon annonce (7/14/30 jours) | Mes annonces → options → « Booster » | ✅ |
| Paiement Mobile Money (Airtel/Moov) | Boost → « Continuer vers le paiement » | ✅ (démo) |
| Confirmation + statut du paiement | « Payer » → feuille de confirmation | ✅ (démo) |
| Reçu de transaction | Statut confirmé → « Voir mon annonce » | ✅ |
| Détail de mon annonce (statut, stats, actions) | Mes annonces → carte publiée/en attente/archivée | ✅ |
| Abonnement agence (Essential/Pro) | Profil → « Abonnement » | ✅ |
| Historique des achats (filtres) | Abonnement → « Historique de facturation » | ✅ |
| Mot de passe oublié + code envoyé | Connexion → « Mot de passe oublié ? » | ✅ (démo) |
| Nouveau mot de passe (force + critères) | OTP de réinitialisation | ✅ |
| Mot de passe modifié (confirmation) | « Enregistrer » du nouveau mot de passe | ✅ |
| Bienvenue sur MI CASA — Succès (post-inscription) | Fin du parcours inscription → profil | ✅ |
| OTP — Code incorrect (bandeau rouge) | Écran OTP (code démo `000000`) | ✅ (démo) |
| Inscription — Consentement requis (aide inline) | Écran d'inscription | ✅ |
| Connexion — Trop de tentatives (verrouillage 5 min) | Écran Connexion (3 tentatives invalides) | ✅ (démo) |
| Signaler cette annonce | Détail → « Signaler cette annonce » | ✅ (démo) |
| Recherche dans les messages (surlignage) | Messages → loupe | ✅ |
| Signaler un message | Discussion → ⋮ → « Signaler un message » | ✅ (démo) |
| Bloquer un utilisateur | Discussion → ⋮ → « Bloquer cet utilisateur » | ✅ (démo) |
| Pièces jointes (photo/document, téléversement) | Discussion → trombone | ✅ (démo) |
| Erreur de pagination des résultats | Pied de la liste Recherche | ✅ (démo) |
| Limite atteinte (quota d'annonces) | Mes annonces → « Nouvelle annonce » (quota plein) | ✅ (démo) |
| Abandonner l'assistant (dialogue) | Bouton retour/fermer du wizard | ✅ |
| Échec d'envoi + réessai | Discussion (1er envoi simulé) | ✅ (démo) |
| Statuts des messages (envoyé/distribué/lu) | Discussion (progression simulée) | ✅ (démo) |
| « En train d'écrire… » + réponse simulée | Discussion (après un envoi réussi) | ✅ (démo) |
| Badges non lus (onglet Messages + conversations, 99+) | Barre de navigation / liste des conversations | ✅ (démo) |
| Confirmation de suppression d'annonce (titre + définitive) | Détail de mon annonce → « Supprimer » | ✅ (démo) |
| Revoir l'onboarding (3 slides en lecture seule) | À propos → « Revoir l'onboarding » | ✅ |
| Autoriser la localisation (prompt + dialogue système simulé) | Paramètres (démo) → « Autoriser la localisation » | ✅ (démo) |
| Suggérer un quartier (ville en pastilles, validation 48 h) | Filtres → « Vous ne trouvez pas votre quartier ? » | ✅ (démo) |
| Signaler un bug (gravité, étapes, infos techniques) | Aide → « Signaler un bug » | ✅ (démo) |
| Noter MI CASA (5 étoiles, feuille modale) | Aide → « Noter MI CASA » | ✅ (démo) |
| Mode portrait requis (verrouillage orientation) | `main.dart` (SystemChrome) | ✅ |
| Partager l'annonce (WhatsApp, copie de lien, autres) | Détail du bien → bouton partager | ✅ (démo) |
| Téléchargement de la facture PDF (progression, échec réseau, réessai) | Reçu de transaction → « Télécharger la facture » | ✅ (démo) |
| Conditions du boost (durée, placement, non-cumul, remboursement) | Écran Boost → « Conditions du boost » | ✅ |
| Détail de la formule (quota, avantages, choix du plan) | Abonnement → « Voir le détail de la formule » | ✅ (démo) |
| Accueil — Tirer pour actualiser | Onglet Accueil (pull-down) | ✅ (démo) |
| Actions sur le message (copier, signaler, supprimer pour moi) | Discussion → appui long sur une bulle | ✅ (démo) |
| Supprimer cette conversation (dialogue de confirmation) | Discussion → ⋮ → « Supprimer cette conversation » | ✅ (démo) |
| Autorisations photos / caméra refusées (2 variantes) | Paramètres (démo) | ✅ (démo) |
| Centre de notifications (lu/non-lu, tout marquer comme lu) | Accueil → cloche | ✅ (démo) |
| Version Android non supportée (détectée vs requise) | Paramètres (démo) | ✅ (démo) |
| Toast système (succès/erreur/info) | Confirmations (avis, bug, copie de message…) | ✅ |
| Paiement refusé (solde insuffisant) | Paramètres → États → « Paiements » | ✅ (démo) |
| Échec du renouvellement d'abonnement | Paramètres → États → « Paiements » | ✅ (démo) |
| Paiement non confirmé (annulé/expiré) | Paramètres → États → « Paiements » | ✅ (démo) |
| Paiement en cours de vérification (délai dépassé) | Paramètres → États → « Paiements » | ✅ (démo) |
| Opérateur indisponible (Moov Money) | Écran Paiement Mobile Money | ✅ (démo) |
| Saisie de recherche (récents, villes, types) | Recherche → tap sur le champ | ✅ |
| Enregistrer la recherche (+ alerte) | Recherche → bookmark | ✅ (démo) |
| Quartiers en sélection multiple | Filtres → champ Quartiers | ✅ |
| Où cherchez-vous ? | Accueil → pastille ville | ✅ |
| Fréquence des alertes | Enregistrer la recherche → carte M'alerter | ✅ |
| Mon agence (tableau de bord) | Profil → « Mon agence » | ✅ (démo) |
| Membres de l'agence (rôles, retrait) | Mon agence → « Membres » | ✅ (démo) |
| Inviter un membre (invitations en attente) | Membres → « Inviter un membre » | ✅ (démo) |
| Vérification de l'agence (4 statuts + aperçu KYC) | Mon agence → « Vérification » | ✅ (démo) |
| Vérification agence — Suspendue (impacts, support conformité) | Vérification → pastille « Suspendu » | ✅ (démo) |
| Document KYC rejeté (motif, remplacement, 2/3 valides) | Vérification (statut rejeté/suspendu) → RCCM | ✅ (démo) |
| Créer mon agence | Paramètres → « Créer mon agence » | ✅ (démo) |
| Modifier l'agence (identité, contact, spécialités) | Mon agence → « Éditer » | ✅ |
| Profil public (complétion progressive) | Profil → avatar / « Voir mon profil public » | ✅ |
| Mes signalements (filtres) | Profil → « Mes signalements » | ✅ (démo) |
| Centre de confidentialité (résumé, suppression) | Paramètres → « Centre de confidentialité » | ✅ |
| Article FAQ (feedback, articles liés) | Aide → question fréquente | ✅ |
| État du service (actualisation) | Aide / Maintenance → « État du service » | ✅ |
| Contacter le support (formulaire) | Aide → « Contacter le support » | ✅ (démo) |
| Licences open source (recherche) | À propos → « Licences » | ✅ |
| Activer les notifications (prompt) | Paramètres → « Activer les notifications » | ✅ (simulé) |
| Thème (clair / sombre / système) | Paramètres → « Thème » | ✅ (sombre « bientôt ») |
| Stockage et cache (142 Mo, vider) | Paramètres → « Stockage et cache » | ✅ (démo) |
| Écrans d'état (hors-ligne, maintenance, mise à jour, erreur, introuvable, suspendu) | Paramètres → « États de l'application » | ✅ |
| Hub d'états de démonstration | Paramètres → « États de l'application » | ✅ |
| Vérification de l'e-mail (lien + renvoi 45 s) | Paramètres → Sécurité → « Adresse e-mail » | ✅ (démo) |
| Changer de numéro (SMS + code OTP) | Paramètres → Sécurité → « Numéro de téléphone » | ✅ (démo) |
| Invitation d'agence (accepter/refuser) | Paramètres (aperçu démo) → « Invitation d'agence » | ✅ (démo) |

Le parcours réel est pilotable de bout en bout : onboarding → inscription
téléphone → OTP → profil → accueil, avec report du numéro, du nom et de la
ville sur l'accueil. Les favoris sont partagés entre l'accueil, la recherche,
le détail, les favoris et le compteur du profil (`FavoritesController`).
Les données affichées sont de démonstration, en attendant Supabase.

## Stack

- Flutter 3.35 / Dart 3.9, Material 3
- `go_router` pour la navigation déclarative
- Polices embarquées : Inter (texte) et Playfair Display (titres)
- `marionette_flutter` pour le pilotage automatisé en debug
- `admin/` : back-office **Next.js 14** + Tailwind (15 écrans : tableau de
  bord, modération, utilisateurs, agences, KYC, signalements, villes,
  paiements, contenu, audit, connexion, MFA, 403) — UI de démonstration
  statique, build de production vert, branchement Supabase au Lot B
- Android : `ga.micasa.app`, minSdk Flutter, cible Android 36

## Démarrer

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
flutter pub get
flutter run                 # appareil Android connecté
flutter run -d chrome       # aperçu web (debug)
```

Tests et qualité :

```bash
flutter analyze
flutter test        # 47 tests widgets + 5 propriétés Glados (100 entrées/propriété)
patrol test         # E2E natif Patrol (appareil/émulateur requis, patrol_cli 4.x)
```

Build Android (APK debug arm64, appareils physiques récents) :

```bash
flutter build apk --debug --target-platform android-arm64
```

Artefact généré : `build/app/outputs/flutter-apk/app-debug.apk`.
Une copie de référence est conservée à la racine : `app-android-arm64-debug.apk`.
Cible les appareils `arm64-v8a` (Android 7.0+, API 24+) — la quasi-totalité
des Samsung Galaxy récents. L'app étant encore en développement, on conserve
ce build simple et rapide ; l'APK universel (toutes architectures : arm32 +
arm64 + x86_64) et le keystore de production seront faits avant publication.

## Architecture

```
lib/
├── app.dart                  # MaterialApp.router, thème, locale fr-GA
├── main.dart                 # bootstrap + Marionette (debug)
├── core/
│   ├── models/               # UserProfile, Listing
│   ├── router/               # routes, création du routeur, popOrGo
│   ├── state/                # FavoritesController (favoris), ThemeController
│   ├── theme/                # couleurs, typographie, espacements, thèmes
│   └── widgets/              # boutons, logo, en-têtes, StatusScaffold…
└── features/
    ├── splash/
    ├── onboarding/
    ├── auth/                 # bienvenue, connexion, inscription, OTP, profil
    ├── home/                 # coquille 5 onglets + accueil
    ├── search/               # résultats, filtres, carte + données démo
    ├── listing/              # détail du bien + galerie photos
    ├── favorites/            # mes favoris
    ├── messages/             # conversations + fil de discussion
    ├── publishing/           # assistant de publication, mes annonces, confirmation
    ├── commerce/             # boost, mobile money, reçu, abonnement, historique
    ├── agency/               # mon agence, membres, invitation, vérification KYC
    ├── states/               # hors-ligne, maintenance, erreurs + hub démo
    └── profile/              # profil, paramètres, aide, légal, confidentialité
```

Conventions :

- un dossier par domaine, écrans dans `presentation/` ;
- jetons de design centralisés dans `core/theme/` (aucune couleur brute dans
  les écrans, sauf tokens de marque) ;
- widgets partagés réutilisables (`CircleIconButton`, `AuthPageHeader`,
  `PrimaryButton`, `SecondaryButton`, `AppLogo`, `LoadingGlide`) ;
- clés `ValueKey` sur les contrôles critiques pour les tests et Marionette.

## Design system

Extrait du design system Stitch :

| Jeton | Valeur |
|---|---|
| Vert profond | `#1F4E3D` |
| Or | `#C9A227` |
| Surface claire | `#FCFDF9` |
| Texte | `#1A1C1B` |
| Espacements | 4 / 8 / 16 / 24 / 32 / 48 |
| Rayons | 4 / 8 / 12 / 16 / 24 |

Les illustrations et photos de démonstration proviennent des maquettes du
projet Stitch et sont optimisées en WebP (`assets/images/`).

## Android

- Identifiant : `ga.micasa.app`
- Permission Internet déclarée pour le backend Supabase, les images distantes
  et les notifications FCM.
- Icône adaptative et splash natif aux couleurs de la marque.
- Seul l'artefact Android est conservé (pas de build iOS dans cet
  environnement, faute de macOS/Xcode).

## Prochaines étapes

Plan détaillé et séquencé : **[PROCHAINES_ETAPES.md](PROCHAINES_ETAPES.md)**
(spécifications par écran issues des maquettes Stitch, schéma Supabase
cible, enchaînement recommandé). En résumé :

1. Derniers écrans mobiles : bien loué, vérification suspendue, document
   KYC rejeté, échec de renouvellement, succès d'inscription, erreurs
   d'auth (OTP, consentement, tentatives), statuts/typing/badges messages.
2. Backend Supabase : Auth OTP, base `properties` + RLS, Storage photos,
   FCM, paiements Mobile Money réels (remplacement des simulations).
3. Publication : keystore, APK universel/AAB, SEO/ASO, CI et
   observabilité. Le back-office Next.js (`admin/`, 15 écrans) est
   scaffoldé et fonctionnel en démo statique ; il reste à le brancher
   sur Supabase (Lot B).

## Environnement

Voir `ENVIRONMENT.md` pour la toolchain Android/Flutter et les limites de la
machine de développement. Les liens d'aperçu en direct sont dans
`LIENS_LIVE.txt` (ports et tokens renouvelés à chaque lancement).

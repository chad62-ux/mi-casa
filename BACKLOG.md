# MI CASA — Backlog d'audit (Marionette + revue statique)

> Audit complet du 11/12/2026 : balayage Marionette écran par écran à
> 390×884 (accueil, recherche/filtres/carte/tri, détail, favoris, profil,
> édition, profil public, mes annonces, aperçu, quota, agence/membres,
> notifications, légal, bloqués, suppression de compte, onboarding de
> relecture) + recherche statique des actions simulées (`_soon`,
> « bientôt disponible ») dans `lib/`.
>
> **Aucun crash ni débordement bloquant** rencontrés pendant le tour ;
> la navigation et les retours arrière sont cohérents partout.
> Les points ci-dessous sont les incohérences et manquants relevés.

## Corrections appliquées (11/12/2026, suite à l'audit)

- **P1-1 Quota** ✅ : propagation des statuts/suppressions fiche → liste
  (`onStatusChanged`/`onDeleted`), quota = annonces actives
  (publiées/en attente/brouillons). Boucle archiver → publier vérifiée en live.
- **P1-2 Nom d'agence** ✅ : « Estuaire Immobilier » partout.
- **P1-3 Compteurs** ✅ : résultats réels (4 biens), clusters fictifs
  supprimés, badge filtres = quartiers sélectionnés (dynamique).
- **P1-4 Avatar édition** : non-reproduit (chargement image asynchrone,
  le code gérait déjà photo/initiales) — vérifié en live avec délai.
- **P1-5 Badge agence** ✅ : « En cours » cohérent avec la carte KYC.
- **P1-6 Membres** ✅ : compteur calculé depuis `demoAgencyMembers`.
- **P1-7 Studio Louis** ✅ : carte « Refusée » ajoutée (+ filtre dédié).
- **P1-8 Notifications** ✅ : interrupteurs désactivés tant que la
  permission système est off.
- **P3** ✅ : onglet « Mentions », en-tête des filtres fixe, statistique
  profil alignée (5 annonces). La feuille de tri se ferme bien à la
  sélection (anomalie live = double tap sur le chip, pas un bug).
- **P4** ✅ : `scripts/build_apk.sh` (caches `/tmp`, purge préventive).

## P1 — Majeur (fonctionnel visible ou incohérence de données)

1. **Boucle quota bloquée dans Mes annonces** — archiver une annonce
   depuis son détail (« Annonce archivée ») ne met à jour ni la liste
   (la villa reste « Publiée ») ni le quota (toujours 3/3) : l'assistant
   de publication reste inaccessible via le FAB. Le bouton du quota
   « Archiver une annonce » se contente de fermer la feuille avec un
   SnackBar d'instruction. → Propager le statut archivé (état partagé
   ou retour de résultat) et/ou laisser le quota se décrémenter.
2. **Nom d'agence incohérent** — « GabImmo Conseil » (carte agent du
   détail d'annonce, profil agence démo) vs « Estuaire Immobilier »
   (Mon agence, profil) vs « Estuaire Immo » (abréviation). Choisir un
   nom canonique unique (Estuaire Immobilier) partout.
3. **Compteurs démo incohérents** — « 128 biens » (recherche, bouton
   des filtres, carte « dans cette zone ») et clusters de carte
   « 14 » / « 8 » alors que 4 annonces existent en démo ; badge du
   bouton filtres « 2 » alors que les filtres par défaut cochés sont
   plus nombreux. → Compter réellement la liste démo ou assumer des
   libellés sans nombre.
4. **Avatar vide sur « Éditer le profil »** — cercle sans photo ni
   initiales, alors que l'onglet Profil affiche la photo de Nadia.
   → Afficher avatar/initiales dans le cercle d'édition.
5. **Statuts agence contradictoires** sur Mon agence : badge
   « Agence vérifiée » et carte « Vérification en cours » simultanés.
   → Aligner sur un seul état démo (en cours, puisque le KYC est
   « en cours ») ou badge seulement si vérifiée.
6. **Compteur membres contradictoire** — « 4 agents actifs » (Mon
   agence) vs « 3 agents actifs · 1 invitation en attente » (Membres).
7. **Annonce refusée fantôme** — la bannière « Annonce refusée ·
   Studio Louis » s'affiche dans Mes annonces, mais aucune carte
   « Studio Louis » n'existe dans la liste.
8. **Préférences de notifications confuses** — bannière
   « Notifications désactivées » (permission système) alors que les
   toggles Messages/Alertes/Statut sont activés. → Clarifier les deux
   niveaux (système vs préférences) ou aligner l'état initial.

## P2 — Fonctionnel simulé (par design démo, à brancher au Lot B)

Actions qui répondent « bientôt disponible » / simulation explicite,
à remplacer par les intégrations réelles (Supabase/FCM/Mobile Money) :

- Partage système et WhatsApp (`share_listing_sheet.dart`), partage du
  reçu/facture (`transaction_receipt_screen.dart`, `invoice_download_screen.dart`).
- Appel de l'agent et WhatsApp depuis la fiche contact (numéro masqué
  en dialogue dans la variante louée).
- « Carte détaillée bientôt disponible » (lien Localisation du détail).
- Ajout de photo de profil, capture d'écran de bug, ouverture des
  réglages système (autorisations photos/caméra), ajout de photo
  depuis les écrans de permission.
- Envois simulés : OTP SMS, lien e-mail de vérification, changement de
  numéro, support (formulaire), suggestion de quartier, signalement de
  bug, notation (aucun lien Play Store), invitation d'agence acceptée/
  refusée, remplacement de document KYC.
- Paiements Mobile Money (délais et statuts simulés, échecs démo),
  génération du PDF de facture (progression simulée, aucun fichier),
  actualisation de l'accueil (pull-to-refresh sans données), progression
  « lu » des messages (temporisée).
- Renouvellement d'abonnement : SnackBar « bientôt disponible »
  (`subscription_screen.dart`).

## P3 — Cosmétique / UX mineure

- Tuiles « Villes populaires » : Franceville et Oyem sans photos
  (icônes sur fond uni) contre photos pour Libreville/Port-Gentil.
- Pastille avatar « NO » (persona démo Nadia) sur l'accueil en mode
  visiteur, sans distinction.
- Statistiques du profil : « 12 annonces » (Profil) vs 4 annonces
  réelles dans Mes annonces ; le profil public affiche en 3ᵉ statistique
  « 2 ans d'ancienneté » quand l'onglet Profil affiche « 4 favoris ».
- Onglet « Mentions légales » tronqué (« Mentions légal… ») dans la
  barre d'onglets Légal à 390 px.
- La feuille « Trier par » ne se ferme pas après sélection (la coche
  se déplace, il faut balayer vers le bas pour fermer).
- Bouton fermer (✕) des Filtres dans l'en-tête défilant : il disparaît
  au scroll, aucun retour fixe visible (le geste retour système aide).
- Le FAB « Nouvelle annonce » masque partiellement la dernière carte
  de Mes annonces (compteur de contacts coupé).
- Pins de prix sur la carte au format court (« 1,45M FCFA ») différent
  des cartes (« 1 450 000 FCFA ») — assumable, à uniformiser si souhaité.
- Image de localisation du détail : illustration statique (pas de
  vraie carte) — limite démo connue.
- Miniatures d'images : en aperçu web, le fallback vert uni apparaît
  brièvement avant le chargement des WebP (APK natif non concerné).

## P4 — Dette technique / outillage (hors écrans)

- **Disque projet (9,8 Go)** : cause racine des échecs de build répétés.
  Caches déplacés sur `/tmp` (`GRADLE_USER_HOME`, `PUB_CACHE` — exports
  indispensables dans tout nouveau script de build, faits dans
  `scripts/run_live.sh`) ; nettoyage npm effectué (~0,9 Go). Reste
  optionnel, sur confirmation : `rea-tools`/`rea-node` (~1,4 Go, outils
  MCP REA) et `~/.cache/nix` (410 Mo).
- **Admin Next.js** : UI complète en démo statique ; `node_modules`
  retiré pour l'espace disque (`cd admin && npm ci` pour relancer),
  routes détail en dur (paramètres d'URL ignorés), branchement
  Supabase/RLS/auth réel restant à faire (schéma dans
  `supabase/schema_draft.sql`).
- **Patrol** : tests écrits (`patrol_test/app_test.dart`), CLI doctor
  OK, mais exécution E2E non vérifiée faute d'appareil/émulateur
  (`/dev/kvm` absent) — à lancer sur le Samsung ou en CI.
- **Maestro** : serveur MCP fonctionnel et vérifié (handshake +
  `list_devices`), aucun flow YAML écrit pour l'instant — base de flows
  de régression à créer (device web `chromium` disponible).
- **Glados** : 5 propriétés vertes ; étendre aux autres fonctions pures
  quand le backend arrivera (validation, prix, dates).
- **Backend (Lot B)** : tout le fonctionnel réel reste à brancher
  (Supabase Auth/DB/Storage, FCM, Mobile Money Airtel/Moov, modération
  réelle) — les écrans sont prêts à recevoir les données.

## Audit nº2 (11/12/2026, après corrections P1/P3)

Rebalayage Marionette complet sur instance fraîche. Corrections P1/P3
revérifiées en live : boucle quota, badge agence, compteurs, sections
de notifications, en-tête filtres fixe, clusters carte supprimés,
avatar (non-reproduit : chargement asynchrone). Nouveaux constats :

- **Bouton filtre de l'accueil mort** (`home_filter`, `onTap: () {}`) :
  aucun effet au tap, confirmé en live. ✅ Corrigé (ouvre les filtres).
- **Téléphone agence à deux formats** : `+241 011 74 28 90` (données
  agence) vs `+241 01 74 28 90` (support conformité). ✅ Harmonisé sur
  le format court unique.
- **Compteurs d'annonces agence** : 5 (statistiques du profil
  personnel, aligné sur Mes annonces), 12 (carte agent du détail),
  18 (profil public agence). ✅ Carte agent alignée sur 18 (périmètre
  agence) ; les trois chiffres correspondent désormais à trois
  périmètres assumés (personnel / agence affichée).
- **Compteurs « villes » de l'écran de saisie** (142/48/36/29/18/11) :
  données fictives de maquette, incohérentes avec les 4 annonces démo —
  même famille que l'ex-« 128 biens » (corrigé dans recherche/carte/
  filtres). Reste à aligner quand le backend fournira les vrais comptes.
- **Avatar du profil public agence** : cercle vide au premier rendu
  (chargement d'image asynchrone, comme l'avatar d'édition) — cosmétique,
  l'image se charge ensuite.
- **Échec de build par kill mémoire** quand l'app live tourne en
  parallèle du build APK (daemon Gradle tué) — procédure : toujours
  mettre le live en pause avant `scripts/build_apk.sh`.

## Audit nº3 — Démo jury : boucle Marionette + traçage statique + inventaires (déc. 2026)

**Méthode.** 3 rotations Marionette, la dernière sans nouveau bug ;
479 handlers tracés statiquement (37 findings F01–F37) et inventaires
par domaine ; corrections appliquées puis 69 tests verts.

### Corrigé avant démo

- **Carte anti-crash** ✅ : la carte de recherche s'ouvre sans planter.
- **Données complètes : 10 annonces** ✅ : catalogue de démo cohérent,
  compteurs recalculés dessus (recherche, carte, villes, agence).
- **Filtres réels + reset** ✅ : critères appliqués aux résultats ;
  `Réinitialiser` rend un catalogue sans critère restrictif.
- **Recherche sans accents** ✅ : ex. `sabliere` retrouve « Sablière ».
- **Accueil filtrable** ✅ : les chips filtrent réellement les sections.
- **Badge filtres réel** ✅ : compteur dynamique des critères actifs.
- **Messagerie** ✅ : 1er envoi OK, fil persistant (aperçu mis à jour),
  suppression de conversation/message sans crash.
- **Favoris curatés + confirmation d'effacement** ✅ : sélection démo
  limitée, `Tout effacer` demande confirmation.
- **Galerie 1 photo** ✅ : seule la vraie photo du bien s'affiche (1/1).
- **Prix vente corrects** ✅ : prix de vente sans « / mois ».
- **Vendeur** ✅ : brouillon persisté, édition pré-remplie,
  certification, statut « Louée » visible, boost réel (bandeau,
  non-cumul sur une annonce déjà boostée).
- **Abonnement** ✅ : renouvelable (feuille de confirmation, succès
  simulé) et formule courante mise à jour après renouvellement.
- **Signalements retrouvés** ✅ : les signalements émis sont listés.
- **Historique alimenté par les achats** ✅ : les achats démo
  alimentent l'historique.
- **Agence partagée** ✅ : édition/création, membres et invitations
  sur un état d'agence commun aux écrans.
- **KYC : retour après remplacement** ✅ : après remplacement d'un
  document, l'écran revient à l'état attendu.
- **Licences réelles** ✅ : `showLicensePage` affiche les licences.
- **Liens CGU / confidentialité tappables** ✅ : ouverture effective.
- **Destinations des notifications réelles** ✅ : chaque notification
  ouvre sa destination (annonce, messages, statut…).
- **Compteurs notifications unifiés** ✅ : source unique pour les
  badges accueil/profil et les non-lues de la boîte.
- **Persistance locale** ✅ (`SharedPreferences`, `demo_persistence.dart`) :
  favoris, profil édité, mode vendeur, état des conversations
  (aperçus, non-lus, suppressions), fils de discussion par contact,
  utilisateurs bloqués, notifications lues + préférences,
  localisation activée, mes annonces (statuts, suppressions,
  publications/brouillons). Local à l'appareil, sans serveur.

### Reste à faire / assumé

- **Backend Supabase + FCM + API marchandes (Lot B)** — impact :
  données locales, aucun push ni paiement réel. Parade : assumé en
  démo, libellés « démo / simulée » affichés.
- **Thème sombre / anglais verrouillés « Bientôt »** — impact :
  « Sombre »/« Automatique » et « English » sans effet. Parade :
  clair et français seuls actifs, ne pas insister en démo.
- **Ville choisie sans filtre catalogue** — impact : la ville saisie
  ne filtre pas le catalogue de recherche. Parade : contournement
  documenté dans `DEMO.md` (filtres / recherche texte).
- **Carte image fixe + recentrage fictif** — impact : fond statique,
  recentrage GPS simulé, pas de carte interactive. Parade : seuls les
  pins de prix sont réels, à annoncer comme tels.
- **Document chat simulé** — impact : pièce jointe PDF/document sans
  sélecteur réel. Parade : ne pas l'utiliser en démo (`DEMO.md`).
- **Réponses auto chat** — impact : réponse identique à chaque envoi.
  Parade : un seul envoi texte en démo, présenté comme simulé.
- **Photos terrain/commerce réutilisées** — impact : visuels non
  spécifiques au bien. Parade : assumé, ne pas les présenter comme
  des photos propres à l'annonce.
- **Référence reçu `MC-2026-8492` codée en dur** (`transaction_receipt_screen.dart`,
  `invoice_download_screen.dart`) — impact : même référence pour toute
  transaction démo. Parade : assumé démo, backend (Lot B) fournira
  la vraie référence.
- **Dates fixes des écrans d'état démo** — impact : dates sans rapport
  avec le jour J. Parade : groupe « APERÇU (DÉMO) » hors parcours.
- **Compteur profil** — impact : « 5 annonces » désormais dynamique,
  mais note `4.9` et ancienneté restent codées en dur. Parade :
  annoncer ces stats comme de l'habillage si elles sont montrées.
- **F03 — Archiver depuis la feuille quota** — impact : la feuille
  répond par un SnackBar-conseil au lieu d'archiver directement.
  Parade : instruction affichée ; la boucle fiche → liste est corrigée.
- **F22 — Tuiles villes génériques** — impact : visuels de tuiles
  génériques pour certaines villes. Parade : compteurs réels, images
  assumées en démo.
- **F24 — « Centre-ville » (Lambaréné) retiré de la feuille quartiers**
  — impact : pas de case quartier dédiée pour Lambaréné. Parade :
  l'annonce reste trouvable par ville + recherche texte.
- **Garde anti-crash carte reportée** — impact : filet supplémentaire
  au-delà du correctif anti-crash appliqué, non en place. Parade :
  rester sur le parcours carte de `DEMO.md`, ne pas la stresser.

### Findings Marionette restants

Croisement fait avec le bilan F01–F37 : les findings Marionette
antérieurs aux correctifs et couverts par un F sont reclassés selon
le statut F ci-dessus ; ne sont affirmés « corrigés » ici que les
items prouvés par le code ou le rapport de boucle.

- **F03, F22, F24** : encore ouverts/assumés (voir « Reste à faire »).
- **Aperçu Estuaire fantôme** — À vérifier / restant : aucune preuve
  live ni code dans les sources accessibles ne permet de le déclarer
  corrigé ; ne pas l'annoncer comme résolu avant re-vérification live.
- **Cloche figée** — À vérifier / restant : les compteurs sont unifiés
  au code (source unique des badges), mais le comportement live de la
  cloche n'est pas prouvé dans les sources accessibles.
- **Garde anti-crash carte reportée** — restant (voir ci-dessus).
- **Tout autre finding Marionette sans équivalent F01–F37 et sans
  preuve code/live** : laissé en « à vérifier », non en « corrigé ».

### Chiffres finaux

- **69 tests verts** après corrections : 52 tests widget/glados
  initiaux + 17 tests de persistance.
- **APK à reconstruire** au moment de l'écriture de cet audit :
  aucun constat de build ni taille d'APK n'est affirmé ici.
- **Vidéo démo 60 s** dans `demo-video/` (`mi-casa-presentation.mp4`) :
  OpenMotion installé mais MCP incompatible Linux
  (`No pinned native runtime for linux-x64`) — Plan B ffmpeg
  (Chromium headless + ffmpeg), voir `demo-video/README-video.md`.

# MI CASA — Prochaines étapes (préparation)

> Document de préparation, rédigé pendant que l'app est encore en
> démonstration (données simulées). Ordre = valeur utilisateur / facilité
> d'intégration. Chaque écran mobile suit les conventions du projet :
> dossier `lib/features/<domaine>/presentation/`, jetons `core/theme/`,
> clés `ValueKey` stables, tests widget dans `test/widget_test.dart`,
> vérification live Marionette à 390×884.

## Lot A — Écrans mobiles restants (Stitch)

### A1. Détail du bien — Loué ✅ Fait
- **Déclencheur naturel** : ouvrir un bien déjà loué depuis la recherche ou
  les favoris (variante de `ListingDetailScreen`, pas un écran séparé).
- **Contenu** (maquette) : badge « Loué » sur la photo, libellé
  « Loué · Indisponible », prix barré/factuel « 1 450 000 FCFA / mois »,
  caractéristiques inchangées, section « Biens similaires disponibles »
  (2 cartes : Duplex Angondjé 1 200 000, Appartement vue mer Batterie IV
  950 000), bandeau bloqué « Ce bien n'est plus disponible » avec boutons
  **Appeler** / **Message** (pas de bouton favori/contacter classique).
- **Impl.** : paramètre `isRented` (ou statut sur le modèle démo) dans
  `listing_detail_screen.dart` ; cartes similaires réutilisant le rendu
  des résultats de recherche.
- **Clés** : `detail_rented_banner`, `detail_similar_*`.
- **Test** : ouvrir le bien loué démo, vérifier le bandeau et les similaires.
- **Effort** : M.

### A2. Vérification agence — Suspendue ✅ Fait
- **Déclencheur** : 4ᵉ statut démo dans `AgencyVerificationScreen`
  (à côté de en attente / vérifiée / rejetée déjà présents), clé
  `kyc_status_suspended`.
- **Contenu** : « Vérification suspendue », réf. `#KYC-2026-041 · 10 mars
  2026`, motif (incohérence RCCM), impacts (annonces masquées, mise en
  ligne désactivée, brouillons/messages en lecture), bloc contact
  « Support conformité MI CASA — support@micasa.ga · +241 01 74 28 90 »,
  bouton « Contacter le support » (réutilise `SupportScreen`).
- **Impl.** : branche dans la carte de statut existante + section impacts
  (même pattern que le refus actuel).
- **Effort** : S.

### A3. Document KYC rejeté (détail d'un document) ✅ Fait
- **Déclencheur** : tap sur un document rejeté dans l'écran Vérification
  (aperçu KYC existant → page détail du rejet).
- **Contenu** : « Registre de commerce », fichier `rccm_ogooue_2026.pdf ·
  1,8 Mo — Rejeté`, motif (« document flou, cachet illisible »), bouton
  « Remplacer le document », « Autres documents — 2/3 valides » (NIF et
  pièce d'identité du gérant déjà validées), note « Réexamen sous 24 h ».
- **Impl.** : nouvel écran `kyc_document_rejected_screen.dart` (agence),
  liste des autres documents réutilisée de l'aperçu KYC.
- **Clés** : `kyc_doc_rejected`, `kyc_doc_replace`.
- **Effort** : S-M.

### A4. Abonnement — Échec du renouvellement ✅ Fait
- **Déclencheur** : 4ᵉ entrée du groupe « Paiements » du hub démo
  (`DemoStatesScreen`, clé `demo_payment_3`) — même pattern que les
  3 états de paiement déjà faits. L'écran Abonnement ne reçoit pas de
  bouton visible (pas de pollution de l'écran réel).
- **Contenu** : en-tête « Abonnement agence », icône erreur, titre
  « Échec du renouvellement », message (« Le paiement Airtel Money de
  45 000 FCFA n'a pas pu être validé… »), tableau : Formule concernée
  « Pack Agence Pro » + pastille « En souffrance », Montant dû
  « 45 000 FCFA », Date d'expiration « 15 déc. 2026 » ; bloc « Impact sur
  votre agence » (quota → archivage au-delà du gratuit, badge vérifié
  suspendu, messages/brouillons conservés) ; boutons « Réessayer le
  paiement » (retour arrière) et « Changer d'opérateur Mobile Money »
  (SnackBar démo).
- **Impl.** : `SubscriptionRenewalFailedScreen` dans
  `publishing/presentation/`, réutilise `StatusInfoRow` (rendu flexible)
  et le pattern carte d'`_statusCard` de `payment_status_screen.dart`.
  Dans le hub, ajouter un enregistrement dédié (l'écran n'est pas un
  `PaymentStatusScreen` : brancher un builder spécifique plutôt que
  l'enum `PaymentOutcome`).
- **Clés** : `renewal_failed_card`, `renewal_retry`,
  `renewal_change_operator`.
- **Test** : hub → `demo_payment_3` → textes ci-dessus → Réessayer
  revient au hub.
- **Effort** : S.

### A5. Bienvenue sur MI CASA — Succès (post-inscription) ✅ Fait
- **Déclencheur naturel** : fin du parcours inscription → OTP → profil.
  S'insère entre la configuration du profil et l'accueil.
- **Contenu** : pastille « Compte activé », titre « Bienvenue sur MI CASA »,
  bénéfices (annonces vérifiées à Libreville/Owendo/Port-Gentil,
  messagerie directe), CTA « Explorer les annonces » et
  « Publier une annonce » (tous deux → accueil avec le profil en extra ;
  le raccourci publication sera branché quand l'assistant aura une
  route d'entrée directe).
- **Impl.** : `features/auth/presentation/welcome_success_screen.dart`,
  paramètre `UserProfile profile`. Dans
  `profile_setup_screen.dart` (fin, `context.go(AppRoutes.home,
  extra: _profile)`), remplacer par un push vers l'écran de succès qui
  fait lui-même le `context.go(home, extra: profile)`. Ajouter la route
  `/welcome-success` dans `app_router.dart` (même pattern que
  `/profile-setup` pour la lecture de l'`extra`).
- **Clés** : `welcome_success_explore`, `welcome_success_publish`.
- **Test** : adapter le parcours complet existant (après le profil,
  l'écran de succès s'affiche ; tap « Explorer les annonces » → accueil
  avec le nom saisi) + assertion des deux CTA.
- **Effort** : S.

### A6. États d'erreur des formulaires d'auth ✅ Fait
- **OTP — Code incorrect** (`otp_screen.dart`, `_verify()` déjà en
  place, auto-vérification quand les 6 cases sont pleines) : définir un
  code démo « faux » explicite (`000000`, commenté comme tel — les tests
  existants entrent d'autres codes et restent verts). Si le code saisi
  est celui-ci : état `_error` → bandeau rouge sous les cases
  (clé `otp_error`, « Code incorrect ou expiré — Vérifiez les 6 chiffres
  ou demandez un nouveau code par SMS. »), cases en bordure d'erreur.
  Un nouveau code correct (ou « Renvoyer le code » existant) efface
  l'erreur et suit le chemin actuel.
- **Inscription — Consentement requis** (`signup_phone_screen.dart`) :
  le SnackBar « Veuillez accepter les CGU et la confidentialité »
  existe déjà quand on soumet sans cocher. Ajouter la ligne d'aide
  inline permanente sous la case (texte Stitch : « Cochez cette case
  pour accepter les CGU et activer l'envoi du code SMS. », clé
  `signup_consent_hint`), toujours affichée en `labelSm` — pas de
  nouvel état à gérer.
- **Connexion — Trop de tentatives** (`login_screen.dart`, `_submit()`
  actuel) : compteur `_attempts` incrémenté à chaque soumission ;
  à 3, verrouillage : bannière « Trop de tentatives » (clé
  `login_locked_banner`, icône horloge), minuteur 05:00 décrémenté
  chaque seconde au format `mm:ss` chiffres tabulaires (clé
  `login_lock_timer`), bouton `login_submit` désactivé, lien
  « Contacter le support » → `SupportScreen`. Timer annulé dans
  `dispose()` ; à 0, déverrouillage automatique et compteur réinitialisé.
  Les tests existants (1 soumission → OTP) restent verts.
  **Attention test** : ne pas utiliser `pumpAndSettle` pendant le
  verrouillage (timer périodique) ; avancer le temps simulé par
  `pump(Duration(...))` jusqu'à déblocage.
- **Effort** : S chacun.

### A7. Discussion — retours visuels (messages) ✅ Fait
- **Statuts des messages** : ajouter un statut par message sortant
  (`envoyé` → coche simple `Icons.check` ; `distribué` → `Icons.done_all`
  gris ; `lu` → `Icons.done_all` vert `scheme.primary`) affiché avec
  l'heure sous la bulle (maquette : légende « Envoyé / Distribué / Lu »
  en pied de fil). Simulation : envoi → envoyé, ~800 ms → distribué,
  à l'arrivée de la réponse entrante → lu. Les messages entrants
  existants gardent leur rendu actuel.
- **En train d'écrire…** : après l'envoi d'un message, bulle entrante
  « En train d'écrire… » (texte + 3 points animés ou mini-spinner,
  clé `chat_typing`) pendant ~1,5-2,5 s simulées, puis la réponse
  entrante existante la remplace. Timer annulé dans `dispose()`
  (attention `pumpAndSettle` dans les tests qui enverront un message :
  avancer le temps simulé explicitement).
- **Badges non lus** : modèle démo des conversations enrichi d'un
  compteur `unread` ; pastille rouge sur la ligne de conversation
  (clé `conv_unread_<id>`) et sur l'onglet Messages de
  `home_shell.dart` (clé `nav_messages_badge`), format « 3 », « 99+ »
  au-delà de 99. Variante maquette : cloche Notifications avec badge
  3 / 99+ en en-tête de l'écran Messages (même widget de pastille).
- **Impl.** : `messages/presentation/` (discussion + liste) et
  `home/presentation/home_shell.dart` (pastille d'onglet).
- **Clés** : `chat_typing`, `nav_messages_badge`, `conv_unread_*`.
- **Effort** : M (badges/typing), S (statuts).

### A8. Divers (petits écrans autonomes) ✅ Fait
- **Confirmation de suppression d'annonce** : action « Supprimer »
  dans le détail de mon annonce (à côté d'archiver) → dialogue
  « Supprimer cette annonce ? … Cette action est définitive. »
  (pattern des dialogues existants, clés `listing_delete_confirm` /
  `listing_delete_cancel`) → retrait simulé de la liste + SnackBar.
- **Revoir l'onboarding** : entrée dans À propos (clé
  `about_onboarding`) qui rouvre les 3 slides existantes en lecture
  seule : ajouter un paramètre `review` à `OnboardingScreen` (dernier
  CTA « Terminer » + croix fermer, retour par `pop` au lieu de naviguer).
- **Autoriser la localisation** : écran clone du prompt de
  notifications (`LocationPromptScreen`, bénéfices proximité/distances/
  alertes de secteur), entrée dans le groupe démo des Paramètres
  (clé `settings_location_prompt`) ; « Autoriser » → SnackBar simulé +
  retour, « Pas maintenant » → retour. Le déclenchement au premier
  lancement viendra avec le Lot B (vraie permission).
- **Suggérer un quartier** : depuis l'écran Filtres, sous le champ
  Quartiers, lien « Vous ne trouvez pas votre quartier ? Proposez-le »
  (clé `filters_suggest_district`) → `SuggestDistrictScreen` : nom du
  quartier, ville en pastilles à choix unique (Libreville, Akanda,
  Owendo, Port-Gentil, Franceville, Lambaréné, Oyem), commentaire
  optionnel, note « Validation sous 48 h… », « Envoyer » (validation
  nom non vide) → SnackBar + retour.
- **Signaler un bug** : entrée dans Aide (clé `help_bug_report`) →
  `ReportBugScreen` sur le patron de `SupportScreen` (à factoriser si
  le temps le permet, sinon écran séparé) : gravité en 3 radio
  (Faible/MODERÉE/Critique avec icônes info/warning/error colorées),
  description, étapes de reproduction, captures max 3 (bouton démo
  « Ajouter une capture » → SnackBar), carte « Informations techniques
  préremplies » (Application v1.0.0, Système, Appareil, Réseau —
  valeurs de démo), « Envoyer » → validation + SnackBar + retour.
- **Noter MI CASA** : feuille 5 étoiles interactives (tap = remplissage
  or, libellé dynamique « Excellent · 5 / 5 » à 5), « Donner mon avis »
  → SnackBar de remerciement, « Pas maintenant » → fermeture.
  Déclencheur démo : entrée dans Aide (clé `help_rate`) ; le
  déclenchement automatique après 1ʳᵉ publication viendra plus tard.
- **Mode portrait requis** : vérifier d'abord si `main.dart` verrouille
  déjà l'orientation portrait ; sinon ajouter le verrouillage
  `SystemChrome` + page de repli paysage (`OrientationBuilder`).
  Faible priorité, à ne faire qu'en fin de Lot A.

## Lot B — Backend Supabase (quand on sort de la démo)

Schéma cible (PostgreSQL + RLS partout, Storage pour photos et KYC) :

| Table | Champs clés | Notes |
|---|---|---|
| `profiles` | id (= auth.users), téléphone, e-mail, ville, rôle | RLS : lecture/édition de son profil |
| `agencies` | nom, RCCM, NIF, statut vérification, ville | badge vérifié |
| `agency_members` | agency_id, user_id, rôle (admin/agent) | invitations par e-mail |
| `properties` | titre, prix, ville/quartier, type, statut (publiée/modération/louée/archivée), boost_until | `seller_id`/`agency_id`, index textuel FR |
| `property_images` | property_id, url Storage, ordre | |
| `favorites` | user_id, property_id | unique (user, property) |
| `conversations` / `messages` | participants, property_id, corps, lu_le, pièce jointe | Realtime pour les statuts lus |
| `reports` | annonce/message, motif, statut | file de modération admin |
| `payments` | référence MC-…, opérateur, montant, statut, plan | idempotence Mobile Money |
| `subscriptions` | agence, formule, périodes, statut | renouvellement + échec (cf. A4) |
| `saved_searches` | critères JSON, fréquence d'alerte | notifications |
| `blocked_users` | bloqueur, bloqué | |

Chantiers : Auth (OTP SMS Gabon + e-mail), Storage (photos compressées
WebP côté client pour les réseaux faibles), FCM (badges A7), API
Airtel Money / Moov Money (serveur, jamais côté client), règles RLS
testées par rôle (visiteur, propriétaire, agent, admin).

## Lot C — Publication & back-office

1. **Keystore de production** + build de publication (APK universel ou
   AAB Play Store) — avant tout envoi sur appareil tiers.
   Ouvrir aussi le thème sombre/système quand toutes les surfaces seront
   tokenisées (aujourd'hui marqués « Bientôt » dans Paramètres).
2. **Admin Next.js** ✅ UI faite (15 écrans : tableau de bord, file de
   modération, détail modération, utilisateurs, détail utilisateur,
   agences, examen KYC, signalements, villes & quartiers, paiements &
   abonnements, contenu, journal d'audit, connexion, MFA, 403) —
   scaffold `admin/` (Next 14 + Tailwind), `tsc` propre, build de
   production vert, routes vérifiées en 200. Reste le branchement
   Supabase (Lot B) : mêmes tables, rôles admin, audit réel.
3. **SEO/ASO** : landing publique Next.js (biens par ville/quartier),
   fiches Play Store FR, captures 390×884 issues des écrans vérifiés.
4. **Qualité** : CI (analyze + test + build), analytics d'usage,
   observabilité crash (Sentry ou équivalent), budget perf bas de gamme.

## Enchaînement recommandé

1. Terminer le build simple en cours (Lot A1-A3) + vérification APK,
   puis relancer l'app live (mise en pause pendant le build pour
   libérer la mémoire).
3. Lot A terminé (A1-A8) ; prochaine étape = Lot B (Supabase, schéma
   brouillon dans `supabase/schema_draft.sql`) puis Lot C.
3. Lot B (Supabase) en parallèle du Lot A dès que le schéma est validé.
4. Lot C une fois le backend en place.

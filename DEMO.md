# MI CASA — Script de démonstration jury

**Durée cible : 10 minutes.** Parcours unique, dans l'ordre, avec les libellés exacts des boutons.
Chaque étape indique le geste, ce qu'il faut dire, et le piège à éviter.

## Avant de commencer

### Pré-requis

- **Option A : APK arm64 installé sur un téléphone Android**, en mode portrait, notifications et clavier prêts. C'est l'appareil de référence pour le partage système et le partage du vrai PDF de facture (mobile uniquement, étape 13).
- **Option B : aperçu web** sur le même scénario. Pour le paiement, **le web est le parcours recommandé** : la confirmation y est simulée sans ouvrir de dialer (étape 13).
- **Partout, ne jamais taper** : `Appeler`, `WhatsApp` (lancements externes qui sortent de la démo).
- Sur web, `Payer` / `Confirmer et payer` sont sûrs : confirmation simulée, aucun dialer ne s'ouvre. Sur le reçu, ne pas utiliser `Partager le reçu` en web (rester sur « Terminer » / retour) ; `Télécharger la facture` est sûr (génération directe, étape 13).
- Sur APK, pendant `Contacter` (étape 7) et le paiement (étape 13), choisir uniquement les voies internes prévues au script (`Envoyer un message`, confirmation simulée). Si le dialer s'ouvre avec le code USSD pré-composé, **ne pas lancer l'appel** : revenir à l'application, la confirmation simulée prend le relais.

### Phrase d'ouverture (30 s)

> « MI CASA est une marketplace immobilière pour Libreville et le Gabon. Je vais vous montrer le parcours complet visiteur, puis vendeur, en 10 minutes. Petit avertissement honnête : nous sommes en démonstration avec des données locales — je vous dirai à chaque étape ce qui est réel dans l'interface et ce qui est simulé en attendant le backend. »

### Plan B express

| Incident | Réaction |
|---|---|
| La feuille de partage système s'ouvre sur APK | La refermer (✕ ou retour) et continuer : seul `Copier le lien` démontre quelque chose. |
| Le dialer USSD s'ouvre (APK uniquement ; sur web, aucun dialer) | Ne pas composer ni valider. Retour arrière vers MI CASA, la confirmation simulée continue. |
| La facture se génère | Génération directe jusqu'à « Facture prête », sans échec forcé (voir étape 13, en option). Sur mobile, seul le partage produit le vrai PDF ; refermer aussitôt la feuille système. |
| Message « bientôt » inattendu (ex. thème Sombre/Automatique) | Ne pas insister : revenir en arrière et reprendre le fil. La liste des zones restantes à éviter est en fin de document. |
| Perte de timing | Sauter l'étape 13 (facture PDF) et l'étape 15 en partie (ne garder que le point Localisation de l'étape 14). |

---

## Parcours minute par minute

### Étape 1 — Onboarding (0:00 → 0:40)

1. Laisser défiler la slide 1 « Des biens vérifiés, partout au Gabon », taper **`Suivant`**.
2. Slide 2 « Contact direct et visites simplifiées », taper **`Suivant`**.
3. Slide 3 « Transactions claires et sécurisées », taper **`Commencer`**.
   - Variante rapide si le temps presse : taper **`Passer`** en haut à droite dès la slide 1 — même arrivée.

> Dire : « Trois promesses : des biens vérifiés, du contact direct, des transactions claires. On y va. »

### Étape 2 — Visiteur (0:40 → 1:05)

- Écran « Bienvenue chez MI CASA » : taper **`Continuer en visiteur`** (en bas).
- Ne taper ni `Créer un compte`, ni `Se connecter` : le parcours visiteur est celui du jury.

> Dire : « Pas d'obligation de compte pour explorer : on continue en visiteur. »

### Étape 3 — Accueil et chips (1:05 → 1:50)

- Sur l'accueil, montrer la barre de chips : `Location`, `Vente`, `Terrain`, `Bureau`, `Commerce`.
- Taper **`Location`** (déjà sélectionnée), puis **`Vente`** : les sections de l'accueil se filtrent vraiment (les sections vides sont masquées, ne pas les chercher). En `Vente`, on voit les 2 biens à vendre — dont le terrain d'Owendo déjà vendu, badge « Vendu » visible dès la découverte normale. Revenir ensuite sur **`Location`**.
- Faire défiler jusqu'aux tuiles villes ; le compteur sous chaque ville (`N bien(s)`) est réel, calculé sur les 10 annonces de démo : **Libreville 3, Akanda 1, Port-Gentil 2, Owendo 2, Franceville 1, Lambaréné 1** — chaque ville affichée a au moins 1 bien. Même chose sur l'écran « Où cherchez-vous ? » et dans « Villes populaires » : compteurs réels, plus aucun chiffre fictif à deux/trois chiffres.

> Dire : « L'accueil oriente par type de transaction, et les chips filtrent vraiment les sections. Les compteurs de villes sont calculés sur les 10 annonces de démonstration : chaque ville a au moins un bien. »

### Étape 4 — Recherche et filtres : les compteurs réels sur 10 annonces (1:50 → 3:10)

1. Onglet **`Recherche`** (barre du bas).
2. Lire à voix haute le compteur en haut des résultats : **« 10 biens trouvés »** — c'est le catalogue complet de démo au départ, sans filtre appliqué (Libreville 3, Akanda 1, Port-Gentil 2, Owendo 2, Franceville 1, Lambaréné 1 ; 2 biens en vente, dont le terrain d'Owendo déjà vendu ; 1 bien loué, le duplex d'Angondjé).
3. Taper le champ `Quartier, type de bien...` pour ouvrir la saisie : les **recherches récentes sont fonctionnelles** (taper une ligne la relance, ✕ retire la ligne) et **« Villes populaires » affiche les compteurs réels** ci-dessus. Taper **`Annuler`** pour revenir sans changer la requête.
   - À dire (ne pas valider une recherche « sabliere » ici : elle filtrerait la liste pour la suite) : « La recherche est insensible aux accents : taper `sabliere` sans accent retrouve bien Sablière. »
4. Taper l'icône « tune » (filtres, à droite du champ).
5. À l'ouverture à froid, l'écran `Filtres` présente ses valeurs par défaut et le bouton du pied affiche « Voir les 2 biens » : ne pas commenter ce chiffre de départ, taper aussitôt **`Réinitialiser`**.
6. **`Réinitialiser` rend le catalogue complet sans aucun critère restrictif** : tous les types cochés, ville **« Toutes les villes »**, quartiers effacés, budgets effacés, chambres sur « Tout », `Meublé uniquement` désactivé. Le bouton se recalcule alors sur **« Voir les 8 biens »** : ce sont les 8 biens en location, car la transaction retombe sur `Location` par défaut. Les 2 biens en vente (villa de Franceville, terrain d'Owendo déjà vendu) réapparaissent dans le segment **`Vente`** — où le budget s'adapte : libellé « Prix de vente (FCFA) » et plafond du curseur relevé pour les prix de vente (ne pas valider en `Vente` avec le maximum resté à 3 000 000 : remonter d'abord le budget).
7. Toujours depuis cet état réinitialisé, activer **`Meublé uniquement`** (« Biens équipés et prêts à habiter ») : le bouton passe à **`Voir les 5 biens`** (villa de Sablière, appartement Batterie IV, duplex d'Angondjé, appartement Balise à Port-Gentil, appartement de Lambaréné). Taper **`Voir les 5 biens`** : la liste est filtrée, l'en-tête passe à « 5 biens trouvés ».
8. Ré-ouvrir les filtres (icône « tune ») : **les filtres se rouvrent avec les critères courants** — `Meublé uniquement` est toujours activé, ville toujours « Toutes les villes ». Taper de nouveau **`Réinitialiser`** puis **`Voir les 8 biens`** pour revenir au catalogue des locations sans critère restrictif.
9. Faire défiler la liste jusqu'en bas : la fin de liste affiche la carte **« Fin des résultats »** (« Les 8 annonces du catalogue de démonstration sont affichées. ») — plus d'erreur permanente en pied de liste.
10. En option (10 s), taper l'icône d'enregistrement de recherche (à côté du compteur, libellé « Enregistrer la recherche ») et enregistrer : message attendu « Recherche enregistrée (démo locale) » — le libellé dit bien qu'il s'agit d'une démo locale.

> Dire : « Point important par rapport à la première présentation : les nombres ne sont plus des chiffres de maquette — ils sont recalculés sur les 10 annonces présentes. 10 au départ, 8 locations après « Réinitialiser », 5 avec « Meublé uniquement ». »

### Étape 5 — Carte (3:10 → 4:00)

1. Depuis la recherche, taper l'icône carte (à côté du compteur / du bouton de tri) — libellé d'accessibilité « Carte des biens ».
2. La carte s'ouvre sans planter, avec les pastilles de prix générées depuis les prix des annonces (jusqu'à 10 biens selon les filtres appliqués ; 8 ici, puisque l'étape 4 s'est terminée sur les locations réinitialisées). Taper une pastille prix (ex. la villa) : la fiche du bien sélectionné se montre en bas.
3. Taper **`Filtres`** en haut à droite pour montrer que les filtres restent accessibles depuis la carte (refermer aussitôt par ✕ / retour).
4. Taper **`Liste`** (pastille en haut à gauche) pour revenir aux résultats.

> Dire : « Même fonds de données, autre lecture : la carte. Le retour à la liste se fait par la pastille `Liste`. Et je le dis franchement : **le fond de carte est toujours une image d'aperçu statique**, seuls les pins de prix sont générés depuis les annonces — ce n'est pas une carte interactive. »

### Étape 6 — Détail d'une annonce : favori, partage, galerie (4:00 → 5:20)

1. Taper la carte **« Villa contemporaine avec piscine »** (Sablière).
2. **Favori** : le cœur en haut de l'en-tête photo est **déjà plein** au premier lancement — la villa fait partie des 4 favoris pré-cochés curatés de la démo (voir étape 8). Ne pas taper le cœur pour « l'ajouter » (un tap le retirerait). Si le cœur est vide parce que l'application a déjà servi à un essai (persistance locale), un tap le remplit : ne continuer que lorsqu'il est plein.
3. **Partage (copie)** : taper l'icône de partage → feuille `Partager l'annonce` → taper **`Copier le lien`**. Message attendu : « Lien copié dans le presse-papiers ». C'est le presse-papiers réel.
   - Ne pas taper `WhatsApp` ni `Autres` dans cette feuille pendant la démo.
4. **Galerie** : taper la grande photo. La galerie plein écran s'ouvre sur la **seule vraie photo du bien (1/1)** : ne pas annoncer un défilement de plusieurs photos. Revenir en arrière.
5. Faire défiler la fiche : la caractéristique **`Meublé`** est réelle pour ce bien (« Oui ») ; en bas, les **annonces similaires sont triées par type puis par ville**. Si le temps le permet, taper **`Voir sur la carte`** dans le bloc localisation : la carte détaillée des biens s'ouvre (même fond d'image fixe qu'à l'étape 5 — ne pas la présenter comme interactive), puis revenir à la fiche.
6. **Badge Vendu/Loué et prix de vente** — à savoir sans quitter la fiche si le timing est serré : depuis la découverte normale (accueil, recherche, carte), le **duplex d'Angondjé affiche le badge « Loué »** et le **terrain du Port d'Owendo le badge « Vendu »** (déjà vendu) ; sur ces biens en vente (villa de Franceville, terrain d'Owendo), le prix s'affiche **sans « / mois »**.

> Dire : « Trois gestes acheteur : le favori déjà marqué, la copie du lien de l'annonce, la photo du bien. Et les badges Loué/Vendu comme les prix de vente sans « / mois » se voient dès la découverte normale. »

### Étape 7 — Profil agence puis contact → message (5:20 → 6:20)

1. Sur la fiche, bloc agent (« Nadia Obiang », « Estuaire Immobilier · 10 annonces ») : taper **`Voir le profil`**.
2. Le profil d'Estuaire Immobilier s'ouvre : grille des annonces de l'agence — les 10 biens de démo, cohérent avec le compteur affiché —, onglet `À propos` disponible. Taper au moins une carte de la grille pour montrer la navigation, puis revenir au profil, puis ← vers la fiche.
   - Le **partage du profil agence est réel** : l'icône de partage en haut du profil fonctionne (refermer aussitôt la feuille système si elle s'ouvre, pour garder le timing ; ne pas choisir `WhatsApp`).
   - Hors parcours chronométré : dans l'espace agence (`Mon agence` → `Membres`), un **profil de membre est cliquable** et ouvre son profil public ; le partage de ce profil public fait une vraie copie presse-papiers (« Lien du profil copié »). Ne pas le chercher sur cet écran de profil agence public.
3. Retour à la fiche : taper **`Contacter`** (barre du bas).
4. Feuille « Contacter l'agent » : taper **`Envoyer un message`**.
   - Ne taper ni `WhatsApp`, ni `Appeler` (lancements externes, hors démo).
5. La discussion s'ouvre sur l'annonce. Dans le champ `Écrire un message...`, saisir : `Bonjour Nadia, la villa à La Sablière est-elle disponible samedi pour une visite ?` puis taper l'icône **Envoyer** (bouton rond vert). **L'envoi réussit du premier coup** : la bulle partante s'affiche immédiatement. Une réponse simulée peut arriver (« En train d'écrire… » puis réponse) : la présenter comme la simulation de démonstration. C'est le **seul envoi texte de la démo** (les réponses automatiques sont identiques à chaque envoi — voir Pièges).

> Dire : « Le contact se fait dans l'application : pas besoin de quitter MI CASA pour ouvrir la conversation. »

### Étape 8 — Favoris (6:20 → 6:50)

1. Revenir en arrière jusqu'à la barre du bas, onglet **`Favoris`**.
2. La liste affiche les **4 favoris pré-cochés curatés** de la démo (et non plus tout le catalogue) : villa de Sablière, appartement Batterie IV, duplex d'Angondjé, bureau du Centre-ville. La villa marquée à l'étape 6 y est donc déjà.
3. En option, montrer **`Tout effacer`** : une **confirmation est demandée** — annuler le dialogue pour ne pas effacer pendant le parcours (l'effacement confirmé viderait la liste).
4. Ouvrir la carte par curiosité (retour immédiat) ou passer directement aux messages.

> Dire : « On retrouve ce qu'on a marqué, synchronisé dans l'application — et « Tout effacer » demande confirmation avant de vider la sélection. »

### Étape 9 — Messages : fil conservé et aperçu à jour (6:50 → 7:20)

1. Onglet **`Messages`**.
2. Sans même l'ouvrir, montrer que **l'aperçu de la conversation avec Nadia est mis à jour** après l'envoi de l'étape 7 : il affiche le dernier message envoyé.
3. Ouvrir la conversation avec Nadia (même fil que l'étape 7) : **le fil est conservé** tel quel, messages de l'étape 7 toujours là — la persistance locale de session garde le fil quand on ressort et rouvre l'écran. **Ne pas renvoyer de message texte** : les réponses automatiques sont identiques à chaque envoi ; l'étape 7 était le seul envoi texte de la démo.
   - À dire si on vous le demande : la suppression d'une conversation dans la liste est effective, et supprimer un message dans le fil Nadia ne plante plus ; la pièce jointe photo, si on annule le sélecteur, n'ajoute plus de fausse photo. Ne les exécuter pas sur ce fil pendant le parcours (on en a encore besoin), et ne pas utiliser la pièce jointe **document/PDF du chat** : simulation sans sélecteur (voir Pièges).

> Dire : « La messagerie est celle du parcours : annonce → contact → fil conservé, avec l'aperçu de la liste mis à jour après l'envoi. »

### Étape 10 — Profil : bascule vendeur en 1 tap (7:20 → 7:50)

1. Onglet **`Profil`**.
2. Taper le segment **`Vendeur`** (à côté de `Acheteur`) : un seul tap. Message attendu : « Mode vendeur activé ».
3. La bannière verte « Mode vendeur actif — Gérez vos annonces, vos boosts et vos revenus » apparaît. Le mode vendeur survit à la fermeture de l'écran et au redémarrage de l'application (persistance locale, voir « Limites assumées »).
4. En option (15 s), taper **`Aperçu du profil public`** : il reflète la bio et la photo éditées dans « Éditer le profil », et son partage fait une vraie copie presse-papiers. Revenir au Profil.

> Dire : « C'est l'ajustement demandé après la première présentation : un tap pour basculer acheteur/vendeur, sans traverser les paramètres. »

### Étape 11 — Mes annonces et « marquer vendu » (7:50 → 8:30)

1. Taper la bannière **`Mode vendeur actif`** (ou la ligne `Mes annonces` du menu Profil) → écran `Mes annonces`, filtré par statuts (`Toutes`, `Publiées`, `En attente`, `Brouillons`, `Archivées`, `Refusées`, `Vendues`).
2. Ouvrir **`Villa contemporaine · La Sablière`** (statut Publiée).
3. Sur ce détail propriétaire, taper le bouton **`Aperçu`** : l'annonce s'affiche en mode aperçu vendeur, avec la bannière « Aperçu – visible par vous uniquement ». C'est câblé : c'est exactement ce que verra un acheteur. Revenir à la fiche propriétaire.
4. Descendre jusqu'au bouton plein largeur **`Marquer vendu`** → dialogue « Marquer comme vendu ? » → confirmer **`Marquer vendu`**.
   - Attendu : message « Annonce marquée comme vendue », l'annonce est retirée des résultats et son statut passe à Vendue dans la liste au retour (la liste est mise à jour : c'est la correction de la boucle quota).
5. Revenir à la liste. **Ouvrir une autre annonce encore active** (ex. `Appartement vue mer · Batterie IV`) pour l'étape suivante — ne pas tenter de booster l'annonce vendue.
   - Nouveau comportement à connaître : **publier une annonce l'ajoute bien à « Mes annonces », en attente**, et cette publication survit au redémarrage (persistance locale). Si, en questions/réponses, vous publiez une annonce, ne la cherchez pas seulement dans le catalogue de recherche : elle est dans « Mes annonces » → `En attente`.

> Dire : « Le vendeur pilote son statut depuis la fiche de son annonce, et la liste se met à jour immédiatement. »

### Étape 12 — Booster l'annonce (8:30 → 9:10)

1. Sur la fiche de l'annonce ouverte à l'étape 11, taper **`Booster`** (bouton plein avec l'éclair).
2. Écran `Booster mon annonce` : une formule est sélectionnée ; taper **`Continuer vers le paiement`**.
3. (Si le bouton `Booster` est absent parce que l'annonce est déjà vendue/archivée : revenir à la liste et ouvrir une autre annonce, puis reprendre ici.)

> Dire : « Le boost est un produit payant : on passe au paiement Mobile Money. »

### Étape 13 — Paiement simulé (web recommandé) → reçu et facture (9:10 → 9:50)

> ✅ **Sur web, exécuter l'étape normalement** : c'est le parcours recommandé pour le paiement. `Payer` / `Confirmer et payer` y déclenchent une confirmation simulée **sans ouvrir de dialer**. Sur APK, le dialer peut s'ouvrir avec le code USSD pré-composé : ne pas lancer l'appel, revenir à l'application (point 3).

1. Écran `Paiement Mobile Money` : opérateur **`Airtel Money`** sélectionné par défaut (alternative : `Moov Money`), numéro pré-rempli `077 45 12 89`. Taper **`Payer`**.
2. Feuille `Confirmer le paiement` : vérifier montant / opérateur / numéro, taper **`Confirmer et payer`**.
3. L'écran de statut affiche la **confirmation simulée** (« Confirmation simulée · démo MI CASA » en pied d'écran). Sur APK uniquement, le code USSD de l'opérateur (`*126#` pour Airtel, `*555#` pour Moov) est composé dans le dialer en arrière-plan. **Ne pas lancer l'appel.** Revenir à MI CASA : la confirmation simulée prend le relais.
   - Dire clairement : « Aujourd'hui, la confirmation est simulée côté application ; le branchement aux API marchandes Airtel/Moov est au roadmap. Et les mentions l'assument : ce ne sont plus des formules de type « Paiement sécurisé » / « Transaction sécurisée », l'interface affiche bien **démo / simulée**. »
4. Après confirmation, taper le bouton **`Voir le reçu`** de l'écran de statut : il ouvre le **reçu** (`Reçu de transaction`, badge « Réussi », montant, produit « Boost N jours · À la une », opérateur, téléphone, référence `MC-2026-8492`).
5. Sur le reçu :
   - **APK uniquement** : `Partager le reçu` ouvre la feuille de partage système (texte du reçu). La refermer aussitôt. **Sur web, ne pas taper** `Partager le reçu` sur cet écran du reçu : rester sur « Terminer » / retour.
   - Optionnel si le timing tient (20 s) : `Télécharger la facture` → la génération part **directement** jusqu'à « Facture prête », sans échec forcé en cours de route (plus de `Réessayer` à attendre) → `Terminer`. Le **vrai PDF n'est généré et partagé que sur mobile** (sur web, le partage de la facture répond « Facture disponible dans l'application mobile »).
6. À savoir si on vous interroge sur l'abonnement (sans dérouler le geste dans le parcours chronométré) : le **renouvellement d'abonnement est câblé** de la même façon — bouton `Renouveler` → feuille « Renouveler l'abonnement » → `Confirmer et payer` → succès simulé.
7. Retour arrière jusqu'à l'onglet `Profil`.

### Étape 14 — Paramètres : localisation et notifications (9:50 → 10:00, compressé)

Si le temps est écoulé, ne garder que le point a (localisation) et enchaîner sur l'étape 15.

1. Onglet **`Profil`** → ligne **`Paramètres`**.
2. **Localisation** : taper **`Localisation`** (à droite : « Non activée ») → écran « Trouvez les biens près de vous » → bouton **`Autoriser la localisation`** → dialogue système simulé « Autoriser la localisation ? » → **`Autoriser`**. Retour aux Paramètres : l'état passe à « Activée ».
   - Dire : « En démo, la demande de permission est simulée par un dialogue interne ; la vraie permission système arrivera avec le backend. »
3. **Notifications** : taper **`Notifications`** → la bannière d'en-tête indique « Notifications désactivées » et les curseurs sont inactifs tant que le niveau système n'est pas activé. Taper **`Activer`** dans la bannière → écran « Restez informé » → **`Activer les notifications`** → dialogue « Autoriser les notifications ? » → **`Autoriser`**. Retour aux préférences : les curseurs (`Messages`, `Alertes de recherche`, `Statut des annonces`, `Offres Premium`, `Nouveautés produit`) deviennent actionnables ; en basculer un (ex. `Messages`) pour le montrer.
   - Dire : « On distingue bien les deux niveaux : l'autorisation système, puis vos préférences par catégorie. Aucun push réel ne part en démo ; en revanche, vos préférences et votre localisation activée sont conservées localement, même après redémarrage de l'application. »
4. Retour ← vers Paramètres, puis ← vers Profil.

### Étape 15 — Aide (clôture, si le temps tient encore)

1. Depuis Profil : ligne **`Aide`** → écran `Aide et support`.
2. Taper la première question **`Comment publier une annonce ?`** : la réponse se déplie en place (accordéon).
3. Taper **`Guide de publication`** (« Comment publier et vérifier une annonce ») → article « Comment publier et vérifier une annonce sur MI CASA ? ». Tester le retour ← (en haut à gauche) : on revient à `Aide et support`, pas à l'accueil.
4. Revenir. Taper **`Signaler un bug`** → formulaire (gravité Faible / Modérée / Critique, description, étapes). Le formulaire seul suffit pour la démo ; revenir ←.
5. Taper **`État du service`** (« Opérationnel ») → écran d'état des services. Revenir ←.

> Phrase de clôture : « MI CASA couvre déjà le parcours complet — découvrir, contacter, publier, vendre, booster, payer — avec une interface française cohérente. Il reste à brancher le backend réel : c'est notre prochain lot, et je vous en ai présenté les limites en toute transparence. »

---

## Les 11 problèmes de la 1re présentation — où en est-on ?

Une ligne par problème, sans embellir.

1. **Boucle quota bloquée dans « Mes annonces »** (archiver ne libérait pas le quota) — **Résolu** : le statut modifié depuis la fiche se propage à la liste et au compteur d'actives.
2. **Nom d'agence incohérent** (« GabImmo Conseil » / « Estuaire Immo » / « Estuaire Immobilier ») — **Résolu** : un seul nom canonique, « Estuaire Immobilier », partout où il est affiché.
3. **Compteurs de recherche fictifs** (« 128 biens », clusters de carte « 14 » / « 8 », badge de filtres faux alors qu'il n'y avait que quelques annonces) — **Résolu** sur recherche, filtres et carte : compteurs recalculés sur les 10 annonces de démo (voir étape 4 : « 10 biens trouvés », « Voir les 8 biens » après « Réinitialiser », « Voir les 5 biens » avec « Meublé uniquement »), et la fin de liste affiche « Fin des résultats » au lieu d'une erreur permanente.
4. **Compteurs d'annonces/notes en dur sur les profils** — **Partiel, réduit / limite démo** : les compteurs d'annonces de l'agence, de la carte agent du détail et du profil public, ainsi que les compteurs de villes (« Où cherchez-vous ? », « Villes populaires », tuiles de l'accueil), sont désormais calculés sur les 10 annonces réelles de démo. Subsistent en dur, à annoncer comme des chiffres d'habillage si on les montre : `5` annonces et `4.9` de note sur l'onglet Profil, `4.9` de note sur le profil public, `8` dans l'écran de vérification suspendue.
5. **Avatar vide sur « Éditer le profil »** — **Résolu pour la démo** : le code affiche bien la photo ou les initiales, le sélecteur de photo est réel, et si la sélection est annulée ou échoue, le message est « Aucune photo sélectionnée » (aucune fausse photo ajoutée). La photo de profil à l'inscription (« Ajouter une photo ») ouvre aussi un vrai sélecteur. Ne pas ouvrir le sélecteur pendant la démo sauf à choisir réellement une photo (voir pièges).
6. **Statuts d'agence contradictoires** (« Agence vérifiée » et « Vérification en cours » au même endroit) — **Résolu** : un seul état affiché, « En cours », cohérent avec la carte KYC.
7. **Compteur de membres contradictoire** (« 4 agents actifs » vs « 3 agents actifs · 1 invitation ») — **Résolu** : le compteur est calculé depuis la liste démo des membres, et un **profil de membre est cliquable** pour ouvrir son profil public (dont le partage fait une vraie copie presse-papiers).
8. **Annonce refusée fantôme** (« Annonce refusée · Studio Louis » sans carte dans la liste) — **Résolu** : la carte « Studio Louis » existe, avec le filtre dédié `Refusées` dans « Mes annonces ».
9. **Préférences de notifications confuses** (bannière « désactivées » avec des curseurs déjà activés) — **Résolu dans l'interface** : les curseurs sont inactifs tant que le niveau système n'est pas activé (voir étape 14) ; l'envoi réel de push reste un limite démo (section suivante).
10. **Bouton filtre de l'accueil mort et en-tête des filtres qui disparaissait au scroll** — **Résolu** : le bouton « tune » de l'accueil ouvre bien les filtres, l'en-tête `Filtres` reste fixe pendant le défilement, et les **chips de l'accueil filtrent vraiment les sections** (les sections vides sont masquées).
11. **Bug n° 11 — « Aide » : les sous-écrans sans retour fonctionnel** — **Résolu statiquement** : chaque ligne de `Aide et support` pousse son écran (article, support, signalement, état du service) et chaque sous-écran dispose d'un retour qui dépile correctement (voir l'audit en annexe du rapport). Reste une limite de contenu : les deux boutons `E-mail` / `WhatsApp` de l'aide ouvrent le même formulaire de support, et les « Articles associés » de l'aide rouvrent le même article — ne pas les présenter comme des contenus distincts.

*Note hors liste : la bascule vendeur en 1 tap (étape 10) et la commission de 5 % incluse dans les prix affichés (écran vendeur) sont des décisions de la 1re présentation, intégrées au parcours.*

---

## Limites assumées de la démo

À dire telles quelles si on vous pose la question — ce sont des choix de stade démo, pas des oublis :

- **Backend simulé, local.** Les données vivent dans l'application : **10 annonces de recherche** (`demoListings` — Libreville 3, Akanda 1, Port-Gentil 2, Owendo 2, Franceville 1, Lambaréné 1 ; 2 en vente dont un terrain déjà vendu, 1 duplex loué), les entrées vendeur de « Mes annonces » (la villa de Sablière, l'appartement Batterie IV, le duplex d'Angondjé et le bureau du Centre-ville, plus le « Studio Louis » refusé — auxquelles s'ajoutent les annonces publiées pendant la session, en attente), conversations et membres en données locales. Aucune donnée ne part sur un serveur, rien n'est partagé entre deux téléphones.
- **Persistance locale ajoutée (relance de l'app = redémarrage à froid sans mock : favoris, profil édité, mode vendeur, fils, conversations lues/supprimées, bloqués, notifications lues, préférences, localisation, mes annonces (statuts/suppressions/publications) survivent à la fermeture de l'écran et au redémarrage de l'app — mais restent LOCAUX à l'appareil).** Conséquence pratique pour la démo : une relance après un essai retrouve l'état laissé (favoris, mode vendeur, annonces marquées vendues…), sans serveur et sans autre appareil.
- **Pas d'API marchandes réelles.** Les mentions affichées disent **démo / simulée** (les anciennes formules du type « Paiement sécurisé » / « Transaction sécurisée » ont disparu). Sur web — parcours recommandé pour le paiement — la confirmation est simulée sans ouvrir de dialer ; sur APK, le code USSD de l'opérateur (`*126#` Airtel, `*555#` Moov) est composé dans le dialer, mais la confirmation reste simulée dans l'application (ne pas lancer l'appel). Ni Airtel Money, ni Moov Money ne sont débitées. Le renouvellement d'abonnement suit le même parcours câblé (feuille de confirmation + succès simulé). La facture va directement à « Facture prête » sans échec forcé ; le vrai PDF n'est généré et partagé que sur mobile.
- **Pas de notifications push réelles.** Les demandes de permission (localisation, notifications) sont des dialogues internes simulés ; aucun push FCM ne peut arriver pendant ou après la démo.
- **Thème sombre et automatique en roadmap.** Dans `Paramètres → Thème`, seules « Clair » s'applique ; « Sombre » et « Automatique » portent la mention « Bientôt » et renvoient un message « disponible dans une prochaine mise à jour ».
- **Anglais en roadmap.** Dans `Paramètres → Langue`, « Français » est l'option actuelle ; « English » est présent mais désactivé (« Prochainement »).
- **Photos et captures branchées là où le parcours les utilise.** Les sélecteurs de photos des annonces (assistant de publication), de profil (inscription et « Éditer le profil » — annuler la sélection affiche « Aucune photo sélectionnée », sans fausse photo) et la capture jointe au signalement de bug sont réels. Restent fabriqués : les écrans « autorisation photos/caméra refusée » du groupe « APERÇU (DÉMO) » des paramètres, sans sélecteur réel.
- **Quelques chiffres de maquette subsistent** (voir problème n° 4) : `5` annonces et `4.9` de note sur l'onglet Profil, `4.9` sur le profil public, la taille de cache affichée dans les paramètres, et métriques vendeur (vues/contacts) : ce sont des valeurs d'habillage, pas des mesures. Les compteurs de villes et les compteurs d'annonces d'agence/profil public sont, eux, calculés sur les 10 annonces de démo.
- **Carte en image fixe.** Le fond de carte (recherche comme lien « Voir sur la carte » du détail) est une image d'aperçu statique : seuls les pins de prix (jusqu'à 10 biens) sont générés depuis les annonces. Le recentrage GPS est simulé. Ne pas présenter la carte comme interactive.
- **Messagerie en simulation locale.** Les réponses automatiques sont identiques à chaque envoi texte (un seul envoi en démo) ; la pièce jointe document/PDF du chat est simulée et n'ouvre aucun sélecteur ; la pièce jointe photo, en revanche, annulée n'ajoute plus de fausse photo. Les suppressions de conversation (liste) et de message (fil) sont effectives localement et ne plantent plus.
- **Envois simulés.** Support, signalement de bug, notation d'app (aucun lien Play Store), suggestion de quartier : les formulaires fonctionnent et confirment localement, mais rien n'est transmis à une équipe.

---

## Pièges à éviter pendant la présentation (ne pas taper)

- **Partout** : `WhatsApp` et `Appeler` de la fiche contact (lancements externes). Sur web, `Payer` / `Confirmer et payer` et `Télécharger la facture` sont sûrs (confirmation et génération simulées/directes, voir étape 13) ; en revanche, sur l'écran du reçu, ne pas taper `Partager le reçu` en web (APK uniquement, feuille à refermer aussitôt) — le vrai PDF de facture ne se partage que sur mobile.
- **Carte (recherche et « Voir sur la carte » du détail)** : le fond est une **image fixe d'aperçu** — ne pas la présenter comme une carte interactive (pas de zoom/panoramique « réel » à annoncer), seuls les pins de prix sont actionnables (générés depuis les prix, jusqu'à 10 biens selon les filtres). Le **recentrage GPS est simulé** : il ne recentre pas sur une vraie position.
- **Messagerie** : pièce jointe **document/PDF du chat = simulée, aucun sélecteur** — ne pas l'utiliser ni promettre un envoi de PDF depuis le chat. Les **réponses automatiques sont identiques** à chaque envoi texte : **un seul envoi texte en démo** (étape 7), ne pas enchaîner. La pièce jointe photo, elle, est sûre à annuler (aucune fausse photo ajoutée).
- **Profil → Éditer le profil** : l'appareil photo sur l'avatar ouvre un vrai sélecteur ; si on annule, le message « Aucune photo sélectionnée » s'affiche (aucune fausse photo). Si on y va pendant la démo, choisir réellement une photo. (À l'inscription, « Ajouter une photo » ouvre aussi un vrai sélecteur.)
- **Aide → Signaler un bug** : le formulaire suffit ; la capture jointe est optionnelle pour la démo.
- **Vérification d'agence / KYC** : les chips des écrans de vérification sont un **sélecteur de maquettes/états**, pas un téléversement réel de document — ne pas les présenter comme un dépôt de pièce.
- **Publication d'annonce** : publier pendant la démo **ajoute bien l'annonce à « Mes annonces », en attente** (nouveau comportement, persistant localement) — ne pas la chercher uniquement dans le catalogue de recherche, et s'attendre à la retrouver en attente au redémarrage.
- **Paramètres → Thème** : `Sombre` et `Automatique` (mention « Bientôt », aucun effet). **Paramètres → Langue** : `English` est grisé/désactivé.
- **Paramètres → groupe « APERÇU (DÉMO) »** : ne pas y entrer pendant la présentation (écrans d'états fabriqués, dont « Autorisation photos/caméra refusée »). L'écran « Version Android non supportée » a maintenant un bouton retour : ce n'est plus un piège de sortie, mais le groupe reste hors parcours.

## Repère d'orientation

Après chaque retour arrière, on doit se retrouver dans l'écran parent attendu : article d'aide → `Aide et support` → Profil ; profil agence → fiche annonce → recherche ; reçu → statut de paiement → annonce / retour. Si un retour vous emmène ailleurs, ne pas insister : reprendre depuis l'onglet de la barre du bas (`Accueil`, `Recherche`, `Favoris`, `Messages`, `Profil`), qui est toujours disponible hors écrans poussés.

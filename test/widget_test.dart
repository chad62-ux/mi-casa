import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'package:oooo/app.dart';
import 'package:oooo/core/state/favorites_controller.dart';
import 'package:oooo/core/theme/app_theme.dart';
import 'package:oooo/core/widgets/app_buttons.dart';
import 'package:oooo/features/auth/presentation/login_screen.dart';
import 'package:oooo/features/auth/presentation/otp_screen.dart';
import 'package:oooo/features/home/presentation/home_shell.dart';
import 'package:oooo/features/listing/presentation/listing_detail_screen.dart';
import 'package:oooo/features/profile/presentation/delete_account_screen.dart';
import 'package:oooo/features/publishing/domain/boost_plan.dart';
import 'package:oooo/features/publishing/presentation/boost_screen.dart';
import 'package:oooo/features/publishing/presentation/payment_screen.dart';
import 'package:oooo/features/publishing/presentation/subscription_screen.dart';
import 'package:oooo/features/publishing/presentation/transaction_receipt_screen.dart';
import 'package:oooo/features/search/data/demo_listings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les tests simulent un téléphone Android courant (390 × 884 logiques),
/// cible principale de l'application.
void _useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 884);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _skipSplash(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<void> _startAtWelcome(WidgetTester tester) async {
  await tester.pumpWidget(const MiCasaApp());
  await _skipSplash(tester);
  await tester.tap(find.text('Passer'));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey('welcome_create_account')), findsOneWidget);
}

Future<void> _goToSignup(WidgetTester tester) async {
  await _startAtWelcome(tester);
  await tester.ensureVisible(
    find.byKey(const ValueKey('welcome_create_account')),
  );
  await tester.tap(find.byKey(const ValueKey('welcome_create_account')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(
    find.byKey(const ValueKey('profile_choice_continue')),
  );
  await tester.tap(find.byKey(const ValueKey('profile_choice_continue')));
  await tester.pumpAndSettle();
}

Future<void> _fillPhoneAndConsent(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const ValueKey('signup_phone')),
    '077 12 34 56',
  );
  await tester.ensureVisible(find.byKey(const ValueKey('signup_consent')));
  await tester.tap(find.byKey(const ValueKey('signup_consent')));
  await tester.pump();
  await tester.ensureVisible(find.byKey(const ValueKey('signup_submit')));
  await tester.tap(find.byKey(const ValueKey('signup_submit')));
  await tester.pumpAndSettle();
}

/// Fausse plateforme image pour les tests : retourne une vraie image
/// (octets factices) pour exercer les aperçus photos.
class _FakeImagePicker extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => XFile.fromData(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=',
    ),
    name: 'photo_test.png',
  );

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async => [];
}

void main() {
  setUp(() {
    ImagePickerPlatform.instance = _FakeImagePicker();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Le splash affiche la marque puis mène à l’onboarding', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(const MiCasaApp());
    await tester.pump();

    expect(find.text('MI CASA'), findsOneWidget);
    expect(find.text('L’immobilier au Gabon, en confiance'), findsOneWidget);

    await _skipSplash(tester);

    expect(find.text('Passer'), findsOneWidget);
    expect(find.text('Suivant'), findsOneWidget);
    expect(find.text('Des biens vérifiés, partout au Gabon'), findsOneWidget);
  });

  testWidgets('L’écran Bienvenue reste utilisable sur un petit écran', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await _startAtWelcome(tester);

    expect(find.text('Bienvenue chez MI CASA'), findsOneWidget);

    // Les actions principales restent atteignables par défilement.
    await tester.ensureVisible(find.byKey(const ValueKey('welcome_guest')));
    expect(find.byKey(const ValueKey('welcome_guest')), findsOneWidget);
  });

  testWidgets('Le parcours d’inscription transmet le numéro à l’OTP', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await _startAtWelcome(tester);
    await tester.ensureVisible(
      find.byKey(const ValueKey('welcome_create_account')),
    );
    await tester.tap(find.byKey(const ValueKey('welcome_create_account')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_choice_continue')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_choice_continue')));
    await tester.pumpAndSettle();

    expect(find.text('Votre numéro de téléphone'), findsOneWidget);

    await _fillPhoneAndConsent(tester);

    expect(find.text('Vérifiez votre numéro'), findsOneWidget);
    final otp = tester.widget<OtpScreen>(find.byType(OtpScreen));
    expect(otp.phoneNumber, contains('077 12 34 56'));
    expect(otp.isSignup, isTrue);

    // Quitte l'écran OTP pour annuler le minuteur de renvoi.
    await tester.tap(find.text('Changer de numéro'));
    await tester.pumpAndSettle();
    expect(find.text('Votre numéro de téléphone'), findsOneWidget);
  });

  testWidgets('Le parcours complet mène à l’accueil avec le profil saisi', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await _goToSignup(tester);
    await _fillPhoneAndConsent(tester);

    // Collage d'un code complet : les 6 cases sont réparties automatiquement.
    await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '482913');
    await tester.pumpAndSettle();

    expect(find.text('Complétez votre profil'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('profile_setup_name')),
      'Awa Nguema',
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('profile_setup_city')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Port-Gentil').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_setup_continue')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_setup_continue')));
    await tester.pumpAndSettle();

    // Écran de succès post-inscription avant l'accueil.
    expect(find.text('Bienvenue sur MI CASA'), findsOneWidget);
    expect(find.text('Compte activé'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('welcome_success_explore')));
    await tester.pumpAndSettle();

    expect(find.text('À la une'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    // Ville du profil dans la barre supérieure + tuile « Villes populaires ».
    expect(find.text('Port-Gentil'), findsNWidgets(2));
    expect(find.text('AN'), findsOneWidget);

    // Le lien « Voir tout » ouvre l'onglet Recherche.
    await tester.ensureVisible(
      find.byKey(const ValueKey('home_see_all_featured')),
    );
    await tester.tap(find.byKey(const ValueKey('home_see_all_featured')));
    await tester.pumpAndSettle();
    expect(find.text('10 biens trouvés'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('search_card_villa-sabliere')),
      findsOneWidget,
    );
  });

  testWidgets('Les onglets Recherche, Favoris, Messages et Profil sont réels', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    expect(find.text('À la une'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    expect(find.text('10 biens trouvés'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('search_card_villa-sabliere')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav_favorites')));
    await tester.pumpAndSettle();
    expect(find.text('Mes favoris'), findsOneWidget);
    expect(find.text('Villa La Sablière'), findsOneWidget);
    expect(find.text('Libreville · 4 ch.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('favorites_card_villa-sabliere')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    expect(find.text('3 non lus'), findsOneWidget);
    expect(find.text('Nadia Obiang'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('messages_conversation_nadia')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    expect(find.text('Déconnexion'), findsOneWidget);
    expect(find.text('Paramètres'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav_home')));
    await tester.pumpAndSettle();
    expect(find.text('À la une'), findsOneWidget);
  });

  testWidgets('Un favori retiré depuis la recherche disparaît des favoris', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('search_favorite_villa-sabliere')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_favorites')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('favorites_card_villa-sabliere')),
      findsNothing,
    );
    // Compteur des favoris restants (+ badge de non-lus de l'onglet Messages).
    expect(find.text('3'), findsWidgets);

    // Retirer les trois restants affiche l'état vide.
    for (final id in [
      'appartement-batterie-iv',
      'duplex-angondje',
      'bureau-centre-ville',
    ]) {
      await tester.tap(find.byKey(ValueKey('favorites_remove_$id')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('favorites_empty')), findsOneWidget);
  });

  testWidgets('Le détail d’annonce s’ouvre depuis la recherche', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_card_villa-sabliere')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail_price')), findsOneWidget);
    expect(find.text('1 450 000 FCFA / mois'), findsWidgets);
    expect(find.text('Bien vérifié'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);

    // La photo ouvre la galerie plein écran.
    await tester.tap(find.byKey(const ValueKey('detail_photo_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gallery_counter')), findsOneWidget);
    expect(find.text('Pincez pour zoomer'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('gallery_close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail_price')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('detail_description_toggle')),
    );
    await tester.tap(find.byKey(const ValueKey('detail_description_toggle')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gardiennage 24h/24'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('detail_contact')));
    expect(find.text('Contacter'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('detail_back')));
    await tester.tap(find.byKey(const ValueKey('detail_back')));
    await tester.pumpAndSettle();
    expect(find.text('10 biens trouvés'), findsOneWidget);
  });

  testWidgets('Les filtres s’ouvrent depuis la recherche', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_filter')));
    await tester.pumpAndSettle();

    expect(find.text('Filtres'), findsOneWidget);
    expect(find.text('Type de transaction'), findsOneWidget);
    expect(find.byKey(const ValueKey('filter_city')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('filters_apply')));
    // Critères par défaut (location) : les biens à vendre sont exclus.
    expect(find.text('Voir les 2 biens'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('filters_apply')));
    await tester.pumpAndSettle();
    expect(find.text('2 biens trouvés'), findsOneWidget);
  });

  testWidgets('La discussion s’ouvre et envoie un message', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('messages_conversation_nadia')));
    await tester.pumpAndSettle();

    expect(find.text('En ligne'), findsOneWidget);
    expect(find.text('Aujourd’hui'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('discussion_input')),
      'Bonjour, je confirme demain 10h.',
    );
    await tester.tap(find.byKey(const ValueKey('discussion_send')));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour, je confirme demain 10h.'), findsOneWidget);
    // Envoi réussi du premier coup (démo déterministe) : aucun échec simulé.
    expect(find.text('Non envoyé'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('discussion_back')));
    await tester.pumpAndSettle();
    // Nadia lue à l'ouverture : il reste 1 non-lu (Estuaire Immo).
    expect(find.text('1 non lus'), findsOneWidget);
  });

  testWidgets('La carte des biens s’ouvre depuis la recherche', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_map')));
    await tester.pumpAndSettle();

    expect(find.text('10 biens dans cette zone'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('map_pin_villa-sabliere')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('map_pin_appartement-batterie-iv')),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('map_card_appartement-batterie-iv')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail_price')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('detail_back')));
    await tester.tap(find.byKey(const ValueKey('detail_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map_list_button')));
    await tester.pumpAndSettle();
    expect(find.text('10 biens trouvés'), findsOneWidget);
  });

  testWidgets('Le profil agence s’ouvre depuis le profil', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_agency')));
    await tester.tap(find.byKey(const ValueKey('profile_agency')));
    await tester.pumpAndSettle();

    expect(find.text('Estuaire Immobilier'), findsOneWidget);
    expect(find.text('Vérification en cours'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('agency_public_profile')),
    );
    await tester.tap(find.byKey(const ValueKey('agency_public_profile')));
    await tester.pumpAndSettle();
    expect(find.text('Estuaire Immobilier'), findsWidgets);
    expect(find.text('Villa Sablière'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('agency_tab_about')));
    await tester.pumpAndSettle();
    expect(find.text('Informations de l’agence'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('agency_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('agency_back')));
    await tester.pumpAndSettle();
    expect(find.text('Déconnexion'), findsOneWidget);
  });

  testWidgets('La sélection de ville met à jour la pastille d’accueil', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home_city')));
    await tester.pumpAndSettle();
    expect(find.text('Où cherchez-vous ?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ou_city_Port-Gentil')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ou_continue')));
    await tester.pumpAndSettle();
    // Pastille supérieure + tuile « Villes populaires ».
    expect(find.text('Port-Gentil'), findsNWidgets(2));
  });

  testWidgets('Quartiers multiples et fréquence des alertes', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_filter')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('filters_neighborhoods_field')),
    );
    await tester.tap(find.byKey(const ValueKey('filters_neighborhoods_field')));
    await tester.pumpAndSettle();
    expect(find.text('Quartiers'), findsWidgets);
    // Total réel démo : Sablière (1) + Batterie IV (1).
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('neighborhoods_total')))
          .data,
      '2 biens',
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('neighborhood_row_Balise')),
    );
    await tester.tap(find.byKey(const ValueKey('neighborhood_row_Balise')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('neighborhoods_total')))
          .data,
      '3 biens',
    );

    await tester.tap(find.byKey(const ValueKey('neighborhoods_apply')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Balise'), findsWidgets);

    await tester.ensureVisible(find.byKey(const ValueKey('filters_apply')));
    await tester.tap(find.byKey(const ValueKey('filters_apply')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('search_save')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('save_search_alert_card')),
    );
    await tester.tap(find.byKey(const ValueKey('save_search_alert_card')));
    await tester.pumpAndSettle();
    expect(find.text('Fréquence des alertes'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('alert_frequency_Quotidien')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('alert_frequency_save')));
    await tester.pumpAndSettle();
    expect(find.text('Fréquence : Quotidien'), findsOneWidget);
  });

  testWidgets('Pièces jointes dans la discussion', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('messages_conversation_nadia')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('discussion_attach')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discussion_attach_photo')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('discussion_photo_preview')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('discussion_attach')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discussion_attach_document')));
    await tester.pumpAndSettle();
    // Laisse le téléversement simulé se terminer (100 %).
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('discussion_doc_preview')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('discussion_input')),
      'Voici mon dossier.',
    );
    await tester.tap(find.byKey(const ValueKey('discussion_send')));
    await tester.pumpAndSettle();
    // Force le défilement tout en bas pour construire les bulles envoyées.
    final threadScrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('discussion_thread')),
        matching: find.byType(Scrollable),
      ),
    );
    threadScrollable.position.jumpTo(threadScrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Voici mon dossier.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('discussion_sent_photo'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('discussion_sent_doc'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('Erreur de pagination en pied des résultats', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    final resultsScrollable = Scrollable.of(
      tester.element(find.byKey(const ValueKey('search_card_villa-sabliere'))),
    );
    resultsScrollable.position.jumpTo(
      resultsScrollable.position.maxScrollExtent,
    );
    await tester.pumpAndSettle();
    expect(find.text('Fin des résultats'), findsOneWidget);
    expect(find.textContaining('catalogue de démonstration'), findsOneWidget);
  });

  testWidgets('Contacter ouvre la feuille puis la discussion', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_card_villa-sabliere')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('detail_contact')));
    await tester.tap(find.byKey(const ValueKey('detail_contact')));
    await tester.pumpAndSettle();

    expect(find.text('Envoyer un message'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('contact_message')));
    await tester.pumpAndSettle();
    expect(find.text('En ligne'), findsOneWidget);
    expect(find.byKey(const ValueKey('discussion_input')), findsOneWidget);
  });

  testWidgets('Mes annonces filtre par statut', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_listings')));
    await tester.tap(find.byKey(const ValueKey('profile_listings')));
    await tester.pumpAndSettle();

    expect(find.text('Annonce refusée · Studio Louis'), findsOneWidget);
    expect(find.text('342 vues'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('my_listings_filter_Brouillons')),
    );
    await tester.tap(
      find.byKey(const ValueKey('my_listings_filter_Brouillons')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Duplex familial · Angondjé'), findsOneWidget);
    expect(find.text('342 vues'), findsNothing);
  });

  testWidgets('Publication complète en 5 étapes', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_listings')));
    await tester.tap(find.byKey(const ValueKey('profile_listings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my_listings_new')));
    await tester.pumpAndSettle();
    // Quota plein (3/3) : la feuille Limite atteinte s'affiche d'abord.
    expect(find.text('Limite atteinte'), findsOneWidget);
    expect(find.text('3 / 3 annonces actives'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quota_archive')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Archivez une annonce depuis sa fiche'),
      findsOneWidget,
    );
    // Laisse expirer la SnackBar (elle recouvre le pied de l'assistant).
    await tester.pump(const Duration(seconds: 5));

    // Entrée dans l'assistant par les options d'une annonce existante.
    await tester.tap(
      find.byKey(const ValueKey('my_listing_options_villa-sabliere')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('listing_options_edit')));
    await tester.pumpAndSettle();

    // Étape 1 : type.
    expect(find.text('Nouvelle annonce'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('publish_category_Appartement')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('publish_next')));
    await tester.pumpAndSettle();

    // Étape 2 : localisation.
    expect(find.text('Localisation'), findsWidgets);
    expect(find.byKey(const ValueKey('publish_address')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('publish_next')));
    await tester.pumpAndSettle();

    // Étape 3 : détails.
    expect(find.text('Détails du bien'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('publish_beds_inc')));
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('publish_next')));
    await tester.pumpAndSettle();

    // Étape 4 : photos.
    expect(find.text('4 / 20'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('publish_add_photo')));
    await tester.pump();
    expect(find.text('5 / 20'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const ValueKey('publish_next')));
    await tester.pumpAndSettle();

    // Étape 5 : récapitulatif puis publication.
    expect(find.text('Appartement lumineux à La Sablière'), findsOneWidget);
    expect(find.textContaining('5 ch.'), findsWidgets);
    await tester.ensureVisible(find.byKey(const ValueKey('publish_certify')));
    await tester.tap(find.byKey(const ValueKey('publish_certify')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('publish_submit')));
    await tester.tap(find.byKey(const ValueKey('publish_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Annonce envoyée en modération'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('submitted_view_listings')));
    await tester.pumpAndSettle();
    expect(find.text('Annonce refusée · Studio Louis'), findsOneWidget);
  });

  testWidgets('Paramètres mènent à Sécurité puis Notifications', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    expect(find.text('MI CASA · v1.0.0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings_security')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('security_new')),
      'abcdefgh',
    );
    await tester.enterText(
      find.byKey(const ValueKey('security_confirm')),
      'abcd1234',
    );
    await tester.enterText(
      find.byKey(const ValueKey('security_current')),
      'ancien123',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('security_update')));
    await tester.tap(find.byKey(const ValueKey('security_update')));
    await tester.pumpAndSettle();
    expect(find.text('Les mots de passe ne correspondent pas'), findsOneWidget);
    // Laisse expirer la première SnackBar avant la seconde.
    await tester.pump(const Duration(seconds: 5));

    await tester.enterText(
      find.byKey(const ValueKey('security_confirm')),
      'abcdefgh',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('security_update')));
    await tester.tap(find.byKey(const ValueKey('security_update')));
    await tester.pumpAndSettle();
    expect(find.text('Mot de passe mis à jour'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('security_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_notifications')));
    await tester.pumpAndSettle();
    expect(find.text('Notifications désactivées'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('notifications_toggle_Offres Premium')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notifications_activate')));
    await tester.pumpAndSettle();
    expect(find.text('Restez informé'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notifications_prompt_enable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notifications_prompt_allow')));
    await tester.pumpAndSettle();
    expect(find.text('Notifications activées'), findsWidgets);
  });

  testWidgets('Aide, Légal et Utilisateurs bloqués fonctionnent', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings_help')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('help_faq_1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Airtel Money'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('help_back')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings_legal')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('legal_tab_1')));
    await tester.pumpAndSettle();
    expect(find.text('1. Données collectées'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('legal_back')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings_blocked')));
    await tester.pumpAndSettle();
    for (final initials in ['PO', 'SN', 'AH']) {
      await tester.tap(find.byKey(ValueKey('blocked_unblock_$initials')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('blocked_empty')), findsOneWidget);
  });

  testWidgets('Mon agence, membres et invitation fonctionnent', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_agency')));
    await tester.tap(find.byKey(const ValueKey('profile_agency')));
    await tester.pumpAndSettle();
    expect(find.text('Estuaire Immobilier'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('agency_members')));
    await tester.tap(find.byKey(const ValueKey('agency_members')));
    await tester.pumpAndSettle();
    expect(find.text('Nadia Obiang'), findsOneWidget);
    expect(find.text('Kévin Ondo'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('members_invite')));
    await tester.tap(find.byKey(const ValueKey('members_invite')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('invite_contact')),
      'agent.test@estuaire-immo.ga',
    );
    await tester.tap(find.byKey(const ValueKey('invite_role_admin')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('invite_send')));
    await tester.pumpAndSettle();
    expect(find.text('agent.test@estuaire-immo.ga'), findsOneWidget);
    expect(find.textContaining('Invitation envoyée'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('invite_back')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('member_more_mn')));
    await tester.tap(find.byKey(const ValueKey('member_more_mn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('member_remove')));
    await tester.pumpAndSettle();
    expect(find.text('Retirer ce membre ?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('member_remove_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Marc Nzoghe'), findsNothing);
  });

  testWidgets('Thème, cache et écrans d’état sont accessibles', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings_theme')));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez l’apparence de MI CASA.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('theme_dark')));
    await tester.pump();
    // Sombre est en « Bientôt » non sélectionnable : aucun effet, aucun
    // message ; Appliquer garde le thème Clair et ferme la feuille.
    await tester.tap(find.byKey(const ValueKey('theme_apply')));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez l’apparence de MI CASA.'), findsNothing);
    await tester.pump(const Duration(seconds: 5));

    await tester.ensureVisible(find.byKey(const ValueKey('settings_storage')));
    await tester.tap(find.byKey(const ValueKey('settings_storage')));
    await tester.pumpAndSettle();
    expect(find.text('Vider le cache ?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cache_clear')));
    await tester.pumpAndSettle();
    expect(find.text('142 Mo libérés'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_demo_states')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_demo_states')));
    await tester.pumpAndSettle();
    expect(find.text('États de l’application'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('demo_state_0')));
    await tester.pumpAndSettle();
    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(find.byKey(const ValueKey('offline_retry')), findsOneWidget);
  });

  testWidgets('Aide : article FAQ et état du service', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_help')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('help_article')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('faq_title')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('faq_helpful_yes')));
    await tester.tap(find.byKey(const ValueKey('faq_helpful_yes')));
    await tester.pumpAndSettle();
    expect(find.text('Merci pour votre retour !'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('faq_back')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('help_service_status')),
    );
    await tester.tap(find.byKey(const ValueKey('help_service_status')));
    await tester.pumpAndSettle();
    expect(find.text('Tous les services sont opérationnels'), findsOneWidget);
    expect(find.text('Historique des incidents'), findsOneWidget);
  });

  testWidgets('La suppression de compte demande confirmation', (tester) async {
    _useMobileViewport(tester);
    var deleted = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DeleteAccountScreen(onDeleted: () => deleted = true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('delete_password')),
      'motdepasse',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('delete_submit')));
    await tester.tap(find.byKey(const ValueKey('delete_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer définitivement ?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delete_final_confirm')));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });

  testWidgets('L’aperçu d’annonce affiche la bannière et Modifier', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ListingDetailScreen(
          listing: demoListings[0],
          favorites: FavoritesController(),
          preview: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail_preview_banner')), findsOneWidget);
    expect(find.text('Modifier'), findsOneWidget);
    expect(find.text('Contacter'), findsNothing);
  });

  testWidgets('Boost complet jusqu’au reçu de transaction', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_listings')));
    await tester.tap(find.byKey(const ValueKey('profile_listings')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('my_listing_options_villa-sabliere')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('listing_options_boost')));
    await tester.pumpAndSettle();

    expect(find.text('Choisissez la durée'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('boost_plan_7')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('boost_continue')));
    await tester.pumpAndSettle();

    expect(find.text('Boost 7 jours'), findsOneWidget);
    expect(find.text('15 000 FCFA'), findsWidgets);
    // Airtel et Moov sont tous deux disponibles via USSD.
    expect(
      find.text('Disponible · Confirmation instantanée'),
      findsNWidgets(2),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('payment_pay')));
    await tester.tap(find.byKey(const ValueKey('payment_pay')));
    await tester.pumpAndSettle();
    expect(find.text('Confirmer le paiement'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm_pay')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Validez le paiement sur votre téléphone', skipOffstage: false),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('Boost activé jusqu’au'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('status_view_listing')));
    await tester.pumpAndSettle();
    expect(find.text('Reçu de transaction'), findsOneWidget);
    expect(find.text('15 000 FCFA'), findsWidgets);
    expect(find.text('MC-2026-8492'), findsOneWidget);
  });

  testWidgets('Réinitialisation complète du mot de passe', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('login_forgot_password')),
    );
    await tester.tap(find.byKey(const ValueKey('login_forgot_password')));
    await tester.pumpAndSettle();
    expect(find.text('Mot de passe oublié ?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('forgot_submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('forgot_success_banner')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('forgot_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Vérifiez votre numéro'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '482913');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('new_password_field')),
      'Gabon2026!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('new_password_confirm')),
      'Gabon2026!',
    );
    await tester.pump();
    expect(find.text('Nouveau mot de passe'), findsWidgets);
    expect(find.text('Très fort'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('new_password_save')));
    await tester.tap(find.byKey(const ValueKey('new_password_save')));
    await tester.pumpAndSettle();
    expect(find.text('Mot de passe modifié'), findsOneWidget);
  });

  testWidgets('Signaler une annonce depuis le détail', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ListingDetailScreen(
          listing: demoListings[0],
          favorites: FavoritesController(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('detail_report')));
    await tester.tap(find.byKey(const ValueKey('detail_report')));
    await tester.pumpAndSettle();
    expect(find.text('Signaler cette annonce'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('report_reason_duplicate')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('report_submit')));
    await tester.tap(find.byKey(const ValueKey('report_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Signalement envoyé. Merci.'), findsOneWidget);
  });

  testWidgets('Recherche dans les messages filtre et ouvre la discussion', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('messages_search_open')));
    await tester.pumpAndSettle();
    // Ouverture à vide : toutes les conversations sont affichées.
    expect(find.text('4 résultats'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('message_search_field')),
      'Marc',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 résultat'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('message_search_result_marc-nzoghe')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Marc Nzoghe'), findsWidgets);
  });

  testWidgets('Signaler un message puis bloquer depuis la discussion', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('messages_conversation_nadia')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('discussion_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discussion_report_message')));
    await tester.pumpAndSettle();
    expect(find.text('Signaler ce message'), findsOneWidget);
    expect(find.textContaining('C’est noté pour demain'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('report_message_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discussion_more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discussion_block')));
    await tester.pumpAndSettle();
    expect(find.text('Bloquer cet utilisateur ?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('block_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Utilisateur bloqué'), findsOneWidget);
  });

  testWidgets('Saisie de recherche et enregistrement avec alerte', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_field')));
    await tester.pumpAndSettle();
    expect(find.text('Recherches récentes'), findsOneWidget);
    expect(find.text('Villes populaires'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('search_entry_city_Port-Gentil')),
    );
    await tester.pumpAndSettle();
    // Port-Gentil a 2 annonces démo (Balise + Mandji).
    expect(find.text('2 biens trouvés'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('search_save')));
    await tester.pumpAndSettle();
    expect(find.text('Enregistrer la recherche'), findsWidgets);

    await tester.ensureVisible(
      find.byKey(const ValueKey('save_search_submit')),
    );
    await tester.tap(find.byKey(const ValueKey('save_search_submit')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Recherche enregistrée'), findsOneWidget);
  });

  testWidgets('Le détail de mon annonce permet d’archiver', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_listings')));
    await tester.tap(find.byKey(const ValueKey('profile_listings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my_listing_villa-sabliere')));
    await tester.pumpAndSettle();

    expect(find.text('Mon annonce'), findsOneWidget);
    expect(find.text('Boost À la une actif'), findsOneWidget);
    expect(find.text('342'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('my_detail_archive')));
    await tester.tap(find.byKey(const ValueKey('my_detail_archive')));
    await tester.pumpAndSettle();
    expect(find.text('Archiver l’annonce ?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Archiver'));
    await tester.pumpAndSettle();
    expect(find.text('Annonce archivée'), findsOneWidget);
  });

  testWidgets('Abonnement et historique des achats se filtrent', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_subscription')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_subscription')));
    await tester.pumpAndSettle();
    expect(find.text('Pack Agence Pro'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('subscription_history')));
    await tester.pumpAndSettle();
    expect(find.text('Historique des achats'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('history_filter_En attente')));
    await tester.pumpAndSettle();
    expect(find.text('Boost 14 jours — Duplex Angondjé'), findsOneWidget);
    expect(find.text('Boost 7 jours — Villa La Sablière'), findsNothing);
  });

  testWidgets('La connexion par SMS transmet le numéro et le mode connexion', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await _startAtWelcome(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('welcome_login')));
    await tester.tap(find.byKey(const ValueKey('welcome_login')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('login_tab_sms')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login_phone')),
      '+241 06 12 34 56',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit')));
    await tester.tap(find.byKey(const ValueKey('login_submit')));
    await tester.pumpAndSettle();

    final otp = tester.widget<OtpScreen>(find.byType(OtpScreen));
    expect(otp.phoneNumber, '+241 06 12 34 56');
    expect(otp.isSignup, isFalse);

    await tester.tap(find.text('Changer de numéro'));
    await tester.pumpAndSettle();
  });

  testWidgets('Sécurité : vérification e-mail et changement de numéro', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_security')));
    await tester.pumpAndSettle();

    // Vérification de l'adresse e-mail.
    await tester.tap(find.byKey(const ValueKey('security_email')));
    await tester.pumpAndSettle();
    expect(find.text('Confirmez votre adresse e-mail'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('email_verify_send')));
    await tester.pump();
    expect(find.text('Lien de vérification envoyé'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('email_verify_edit')));
    await tester.pump();
    expect(find.text('Envoyer le lien de vérification'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('email_verify_back')));
    await tester.pumpAndSettle();

    // Changement de numéro : saisie → code → confirmation.
    await tester.tap(find.byKey(const ValueKey('security_phone')));
    await tester.pumpAndSettle();
    expect(find.text('+241 077 45 12 89'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('change_phone_send')));
    await tester.tap(find.byKey(const ValueKey('change_phone_send')));
    await tester.pump();
    expect(find.textContaining('Code de vérification'), findsWidgets);
    await tester.enterText(
      find.byKey(const ValueKey('change_phone_code')),
      '123456',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('change_phone_validate')),
    );
    await tester.tap(find.byKey(const ValueKey('change_phone_validate')));
    await tester.pump();
    expect(find.text('Numéro mis à jour'), findsOneWidget);
    expect(find.textContaining('+241 066 12 84 31'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('change_phone_done')));
    await tester.pumpAndSettle();
    expect(find.text('Sécurité'), findsWidgets);
  });

  testWidgets('Invitation d’agence accessible depuis les paramètres', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_agency_invitation')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_agency_invitation')));
    await tester.pumpAndSettle();
    expect(find.text('Estuaire Immo'), findsOneWidget);
    expect(find.text('Agent immobilier'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('agency_invitation_accept')),
    );
    // E-mail destinataire ≠ compte connecté : « Accepter » est désactivé.
    final acceptButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('agency_invitation_accept')),
    );
    expect(acceptButton.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('agency_invitation_decline')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('agency_invitation_decline_confirm')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('agency_invitation_accept')),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('États de paiement en échec depuis le hub de démo', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_demo_states')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_demo_states')));
    await tester.pumpAndSettle();

    // Solde insuffisant.
    await tester.ensureVisible(find.byKey(const ValueKey('demo_payment_0')));
    await tester.tap(find.byKey(const ValueKey('demo_payment_0')));
    await tester.pumpAndSettle();
    expect(find.text('Échec du paiement'), findsOneWidget);
    expect(find.text('Paiement refusé'), findsOneWidget);
    expect(find.textContaining('Solde insuffisant'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('status_back')));
    await tester.pumpAndSettle();

    // Paiement non confirmé.
    await tester.tap(find.byKey(const ValueKey('demo_payment_1')));
    await tester.pumpAndSettle();
    expect(find.text('Paiement non confirmé'), findsOneWidget);
    expect(find.text('Annulé'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('status_back')));
    await tester.pumpAndSettle();

    // Vérification longue : l'actualisation confirme le paiement.
    await tester.ensureVisible(find.byKey(const ValueKey('demo_payment_2')));
    await tester.tap(find.byKey(const ValueKey('demo_payment_2')));
    await tester.pumpAndSettle();
    expect(find.text('Paiement en cours de vérification'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('status_refresh')));
    await tester.tap(find.byKey(const ValueKey('status_refresh')));
    await tester.pump();
    expect(find.text('Vérification en cours…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('Boost activé'), findsOneWidget);
  });

  testWidgets('Bien loué, vérification suspendue et document KYC rejeté', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();

    // A1 — Détail du bien loué (aperçu démo depuis les paramètres).
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_rented_demo')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_rented_demo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail_rented_badge')), findsOneWidget);
    expect(find.text('Loué · Indisponible'), findsOneWidget);
    expect(find.text('Ce bien n’est plus disponible'), findsOneWidget);
    expect(find.byKey(const ValueKey('detail_call')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail_message')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('detail_similar_see_all')),
    );
    expect(find.text('Biens similaires disponibles'), findsOneWidget);
    expect(find.text('Disponible · Location'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('detail_call')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Numéro masqué'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('detail_back')));
    await tester.tap(find.byKey(const ValueKey('detail_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_back')));
    await tester.pumpAndSettle();

    // A2 — Vérification agence suspendue.
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_verification')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_verification')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('kyc_status_suspended')));
    await tester.pumpAndSettle();
    expect(find.text('Vérification suspendue'), findsOneWidget);
    expect(find.text('Impact sur vos annonces'), findsOneWidget);
    expect(find.text('Support conformité MI CASA'), findsOneWidget);

    // A3 — Document KYC rejeté.
    await tester.tap(find.byKey(const ValueKey('kyc_status_rejected')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('kyc_document_rccm')));
    await tester.tap(find.byKey(const ValueKey('kyc_document_rccm')));
    await tester.pumpAndSettle();
    expect(find.text('Motif du rejet'), findsOneWidget);
    expect(find.text('2 / 3 valides'), findsOneWidget);
    expect(find.text('Attestation NIF'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('kyc_doc_replace')));
    await tester.tap(find.byKey(const ValueKey('kyc_doc_replace')));
    await tester.pumpAndSettle();
    expect(find.text('Scan remplacé — réexamen sous 24 h'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Échec du renouvellement d’abonnement depuis le hub démo', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_demo_states')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_demo_states')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('demo_payment_3')));
    await tester.tap(find.byKey(const ValueKey('demo_payment_3')));
    await tester.pumpAndSettle();

    expect(find.text('Échec du renouvellement'), findsOneWidget);
    expect(find.text('Pack Agence Pro'), findsOneWidget);
    expect(find.text('En souffrance'), findsOneWidget);
    expect(find.text('45 000 FCFA'), findsWidgets);
    expect(find.text('Impact sur votre agence'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('renewal_retry')));
    await tester.tap(find.byKey(const ValueKey('renewal_retry')));
    await tester.pumpAndSettle();
    expect(find.text('États de l’application'), findsWidgets);
  });

  testWidgets('Connexion : verrouillage après trois tentatives invalides', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await _startAtWelcome(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('welcome_login')));
    await tester.tap(find.byKey(const ValueKey('welcome_login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login_email')),
      'nadia@micasa.ga',
    );
    await tester.enterText(find.byKey(const ValueKey('login_password')), '123');

    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(find.byKey(const ValueKey('login_submit')));
      await tester.tap(find.byKey(const ValueKey('login_submit')));
      await tester.pump();
    }

    expect(find.byKey(const ValueKey('login_locked_banner')), findsOneWidget);
    expect(find.text('Trop de tentatives'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('login_lock_timer'))).data,
      '05:00',
    );
    expect(
      tester
          .widget<PrimaryButton>(find.byKey(const ValueKey('login_submit')))
          .onPressed,
      isNull,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('login_lock_support')),
    );
    await tester.tap(find.byKey(const ValueKey('login_lock_support')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('support_subject')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('support_back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Le minuteur déverrouille automatiquement après 5 minutes.
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login_locked_banner')), findsNothing);
    expect(
      tester
          .widget<PrimaryButton>(find.byKey(const ValueKey('login_submit')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Inscription : aide au consentement et OTP incorrect', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await _goToSignup(tester);

    expect(
      find.textContaining('Cochez cette case pour accepter les CGU'),
      findsOneWidget,
    );

    await _fillPhoneAndConsent(tester);

    // Code démo volontairement refusé.
    await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '000000');
    await tester.pump();
    expect(find.byKey(const ValueKey('otp_error')), findsOneWidget);
    expect(find.text('Code incorrect ou expiré'), findsOneWidget);

    // Un nouveau code (différent) est accepté et mène au profil.
    await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Complétez votre profil'), findsOneWidget);
  });

  testWidgets('Discussion : statuts, saisie en cours et badge d’onglet', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    // Badge de non-lus sur l'onglet Messages (Nadia déjà lue par le test
    // de discussion précédent : il ne reste qu'Estuaire Immo = 1).
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('nav_messages_badge')),
              matching: find.byType(Text),
            ),
          )
          .data,
      '1',
    );

    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('messages_conversation_nadia')));
    await tester.pumpAndSettle();

    // Premier envoi : réussi immédiatement (démo déterministe).
    // Pumps de 100 ms : laisse le scroll animé se terminer sans franchir
    // les seuils simulés (distribué 800 ms, saisie 900 ms, réponse 2,4 s).
    await tester.enterText(
      find.byKey(const ValueKey('discussion_input')),
      'Premier message',
    );
    await tester.tap(find.byKey(const ValueKey('discussion_send')));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Non envoyé'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('discussion_message_out_4')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('chat_typing')), findsNothing);

    // ~900 ms : distribué + « en train d'écrire… » du correspondant.
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('chat_typing')), findsOneWidget);

    // ~2,5 s : réponse entrante, saisie terminée, messages marqués lus.
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('chat_typing')), findsNothing);
    expect(
      find.text('Bien reçu ! Je vérifie et je vous confirme très vite.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('discussion_message_out_4')),
        matching: find.byIcon(Icons.check),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('Suppression, revoir l’onboarding et localisation', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    // Suppression d'annonce avec confirmation détaillée.
    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_listings')));
    await tester.tap(find.byKey(const ValueKey('profile_listings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my_listing_villa-sabliere')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('my_detail_delete')));
    await tester.tap(find.byKey(const ValueKey('my_detail_delete')));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer l’annonce ?'), findsWidgets);
    expect(find.textContaining('définitive'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('listing_delete_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Annonce supprimée'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('my_listings_back')));
    await tester.pumpAndSettle();

    // Revoir l'onboarding depuis À propos.
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('settings_about')));
    await tester.tap(find.byKey(const ValueKey('settings_about')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('about_onboarding')));
    await tester.tap(find.byKey(const ValueKey('about_onboarding')));
    await tester.pumpAndSettle();
    expect(find.text('Revoir l’onboarding'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(find.text('À propos'), findsWidgets);

    // Prompt de localisation depuis les paramètres (démo).
    await tester.tap(find.byKey(const ValueKey('about_back')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_location_prompt')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_location_prompt')));
    await tester.pumpAndSettle();
    expect(find.text('Trouvez les biens près de vous'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('location_prompt_enable')));
    await tester.pumpAndSettle();
    expect(find.text('Autoriser la localisation ?'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('location_prompt_allow')));
    await tester.pumpAndSettle();
    expect(find.text('Localisation activée'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Suggérer un quartier, bug et notation', (tester) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    // Suggestion de quartier depuis les filtres.
    await tester.tap(find.byKey(const ValueKey('nav_search')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search_filter')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('filters_suggest_district')),
    );
    await tester.tap(find.byKey(const ValueKey('filters_suggest_district')));
    await tester.pumpAndSettle();
    expect(find.text('Suggérer un quartier'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('suggest_name')),
      'Nzeng-Ayong',
    );
    await tester.tap(find.byKey(const ValueKey('suggest_city_Owendo')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('suggest_submit')));
    await tester.tap(find.byKey(const ValueKey('suggest_submit')));
    await tester.pumpAndSettle();
    expect(
      find.text('Suggestion envoyée — validation sous 48 h'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Retour à l'accueil (fermeture des filtres) avant le profil.
    await tester.ensureVisible(find.byKey(const ValueKey('filters_close')));
    await tester.tap(find.byKey(const ValueKey('filters_close')));
    await tester.pumpAndSettle();

    // Signalement de bug et notation depuis l'aide.
    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_help')));
    await tester.tap(find.byKey(const ValueKey('profile_help')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('help_bug_report')));
    await tester.tap(find.byKey(const ValueKey('help_bug_report')));
    await tester.pumpAndSettle();
    expect(find.text('Gravité du problème'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bug_severity_critique')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('bug_description')),
      'Le paiement échoue sur le premier essai.',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('bug_submit')));
    await tester.tap(find.byKey(const ValueKey('bug_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Bug signalé — merci !'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('help_rate')));
    await tester.tap(find.byKey(const ValueKey('help_rate')));
    await tester.pumpAndSettle();
    expect(find.text('MI CASA vous plaît ?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rate_star_5')));
    await tester.pump();
    expect(find.text('Excellent · 5 / 5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rate_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Merci pour votre avis !'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Partage, facture, conditions du boost et détail de formule', (
    tester,
  ) async {
    _useMobileViewport(tester);

    // Partage de l'annonce depuis le détail.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ListingDetailScreen(
          listing: demoListings.first,
          favorites: FavoritesController(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail_share')));
    await tester.pumpAndSettle();
    expect(find.text('Partager l’annonce'), findsWidgets);
    expect(
      find.textContaining('micasa.ga/annonces/villa-sabliere'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('share_copy')));
    await tester.pumpAndSettle();
    expect(find.text('Lien copié dans le presse-papiers'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Facture PDF : génération directe jusqu'à « Facture prête ».
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TransactionReceiptScreen(
          listing: demoListings.first,
          plan: BoostPlan.plans[1],
          operator: MobileOperator.airtel,
          phoneFull: '+241 077 45 12 89',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('receipt_invoice')));
    await tester.tap(find.byKey(const ValueKey('receipt_invoice')));
    await tester.pumpAndSettle();
    expect(find.text('Facture PDF'), findsWidgets);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('Facture prête'), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice_share')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('invoice_done')));
    await tester.pumpAndSettle();

    // Conditions du boost depuis l'écran Boost.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BoostScreen(listing: demoListings.first),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('boost_terms')));
    await tester.pumpAndSettle();
    expect(find.text('Conditions du boost'), findsWidgets);
    expect(find.text('Non-cumul des boosts'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('boost_terms_accept')),
    );
    await tester.tap(find.byKey(const ValueKey('boost_terms_accept')));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez la durée'), findsOneWidget);

    // Détail de la formule depuis l'abonnement.
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const SubscriptionScreen()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('subscription_plan_details')),
    );
    await tester.tap(find.byKey(const ValueKey('subscription_plan_details')));
    await tester.pumpAndSettle();
    expect(find.text('Pack Agence Pro'), findsWidgets);
    expect(find.text('Annonces actives illimitées'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan_detail_choose')));
    await tester.pumpAndSettle();
    expect(find.text('Changer ou renouveler'), findsOneWidget);
  });

  testWidgets('Pull-to-refresh, actions message et suppression', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    // Actualisation de l'accueil.
    final refreshFuture = tester
        .widget<RefreshIndicator>(find.byKey(const ValueKey('home_refresh')))
        .onRefresh();
    await tester.pump(const Duration(seconds: 1));
    await refreshFuture;
    await tester.pump();
    expect(find.text('Accueil actualisé'), findsOneWidget);
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    // Actions sur un message (appui long) : copie.
    await tester.tap(find.byKey(const ValueKey('nav_messages')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('messages_conversation_nadia')));
    await tester.pumpAndSettle();
    await tester.longPress(
      find.byKey(const ValueKey('discussion_message_out_2')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Copier'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('msg_action_copy')));
    await tester.pumpAndSettle();
    expect(find.text('Message copié'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Suppression de la conversation depuis les options.
    await tester.tap(find.byKey(const ValueKey('discussion_more')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('discussion_delete_conversation')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Supprimer cette conversation ?'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('conversation_delete_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Conversation supprimée'), findsOneWidget);
    // Nadia lue et supprimée : il ne reste qu'Estuaire Immo (1 non-lu).
    expect(find.text('1 non lus'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Notifications, autorisations photos et version Android', (
    tester,
  ) async {
    _useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeShell()),
    );
    await tester.pumpAndSettle();

    // Centre de notifications depuis la cloche de l'accueil.
    await tester.tap(find.byKey(const ValueKey('home_notifications')));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau message'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notifications_unread_dot_0')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('notifications_mark_all')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('notifications_unread_dot_0')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('notifications_back')));
    await tester.pumpAndSettle();

    // Autorisations photos / caméra refusées (aperçu démo).
    await tester.tap(find.byKey(const ValueKey('nav_profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('profile_settings')));
    await tester.tap(find.byKey(const ValueKey('profile_settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_photo_permission')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_photo_permission')));
    await tester.pumpAndSettle();
    expect(find.text('Accès aux photos refusé'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('photo_perm_back')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_camera_permission')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_camera_permission')));
    await tester.pumpAndSettle();
    expect(find.text('Accès à la caméra refusé'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('photo_perm_back')));
    await tester.pumpAndSettle();

    // Version Android non supportée (aperçu démo).
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_unsupported_version')),
    );
    await tester.tap(
      find.byKey(const ValueKey('settings_unsupported_version')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Version Android non supportée'), findsOneWidget);
    expect(find.text('Android 9.0'), findsOneWidget);
  });
}

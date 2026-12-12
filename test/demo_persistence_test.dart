import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:oooo/core/persistence/demo_persistence.dart';

void main() {
  group('DemoPersistence', () {
    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('favoris : save puis load retrouve les ids', () async {
      await DemoPersistence.saveFavorites([
        'villa-sabliere',
        'appartement-batterie-iv',
      ]);

      expect(
        await DemoPersistence.loadFavorites(),
        orderedEquals(['villa-sabliere', 'appartement-batterie-iv']),
      );
    });

    test('favoris : load sans sauvegarde retourne null', () async {
      expect(await DemoPersistence.loadFavorites(), isNull);
    });

    test('profil JSON : save puis load retrouve les champs', () async {
      await DemoPersistence.saveProfileJson({
        'fullName': 'Awa Nguema',
        'city': 'Port-Gentil',
        'phone': '+241 077 12 34 56',
        'agencyName': 'Estuaire Immobilier',
        'bio': 'Agente immobilière à Port-Gentil',
        'role': 'agent',
        'avatarBytesBase64': 'QUJDREVGRw==',
      });

      final loaded = await DemoPersistence.loadProfileJson();
      expect(loaded, isNotNull);
      expect(loaded!['fullName'], 'Awa Nguema');
      expect(loaded['city'], 'Port-Gentil');
      expect(loaded['phone'], '+241 077 12 34 56');
      // L'avatar est stocké en base64 opaque : il doit ressortir à l'identique.
      expect(loaded['avatarBytesBase64'], 'QUJDREVGRw==');
    });

    test('mode vendeur : true puis false en aller-retour', () async {
      await DemoPersistence.saveSellerMode(true);
      expect(await DemoPersistence.loadSellerMode(), isTrue);

      await DemoPersistence.saveSellerMode(false);
      expect(await DemoPersistence.loadSellerMode(), isFalse);
    });

    test('mode vendeur : load sans sauvegarde retourne null', () async {
      expect(await DemoPersistence.loadSellerMode(), isNull);
    });

    test('conversations : save puis load (deleted + previews)', () async {
      await DemoPersistence.saveConversationsState({
        'deleted': ['clarisse-mba'],
        'previews': {
          'nadia': {
            'preview': 'C’est noté pour demain à 10h00.',
            'time': '10:42',
            'unread': 0,
          },
          'marc-nzoghe': {
            'preview': 'Le duplex est toujours disponible.',
            'time': 'Lun',
            'unread': 2,
          },
        },
      });

      final loaded = await DemoPersistence.loadConversationsState();
      expect(loaded, isNotNull);
      expect(loaded!['deleted'], orderedEquals(['clarisse-mba']));
      final previews = loaded['previews'] as Map<String, dynamic>;
      final nadia = previews['nadia'] as Map<String, dynamic>;
      expect(nadia['preview'], 'C’est noté pour demain à 10h00.');
      expect(nadia['time'], '10:42');
      expect(nadia['unread'], 0);
      final marc = previews['marc-nzoghe'] as Map<String, dynamic>;
      expect(marc['preview'], 'Le duplex est toujours disponible.');
      expect(marc['unread'], 2);
    });

    test('thread : saveThread puis loadThread retrouve les messages', () async {
      await DemoPersistence.saveThread('nadia', [
        {
          'text': 'Bonjour, la villa est-elle disponible ?',
          'time': '17:20',
          'outgoing': true,
          'read': true,
        },
        {
          'text': 'Oui, demain 10h si cela vous convient.',
          'time': '17:28',
          'outgoing': false,
          'read': false,
        },
      ]);

      final loaded = await DemoPersistence.loadThread('nadia');
      expect(loaded, isNotNull);
      expect(loaded, hasLength(2));

      final first = loaded![0] as Map<String, dynamic>;
      expect(first['text'], 'Bonjour, la villa est-elle disponible ?');
      expect(first['outgoing'], isTrue);
      expect(first['read'], isTrue);

      final second = loaded[1] as Map<String, dynamic>;
      expect(second['text'], 'Oui, demain 10h si cela vous convient.');
      expect(second['outgoing'], isFalse);
      expect(second['read'], isFalse);
    });

    test('thread : deleteThread fait passer loadThread à null', () async {
      await DemoPersistence.saveThread('nadia', [
        {'text': 'À supprimer', 'time': '09:00', 'outgoing': true},
      ]);
      expect(await DemoPersistence.loadThread('nadia'), isNotNull);

      await DemoPersistence.deleteThread('nadia');
      expect(await DemoPersistence.loadThread('nadia'), isNull);
    });

    test('thread : loadThread sans sauvegarde retourne null', () async {
      expect(await DemoPersistence.loadThread('nadia'), isNull);
    });

    test('bloqués : save puis load retrouve les noms', () async {
      await DemoPersistence.saveBlocked(['Paul Ondo', 'Sara Nzoghe']);

      expect(
        await DemoPersistence.loadBlocked(),
        orderedEquals(['Paul Ondo', 'Sara Nzoghe']),
      );
    });

    test('bloqués : load sans sauvegarde retourne null', () async {
      expect(await DemoPersistence.loadBlocked(), isNull);
    });

    test('notifs : read flags en aller-retour', () async {
      await DemoPersistence.saveNotifRead([true, false, true]);

      expect(
        await DemoPersistence.loadNotifRead(),
        orderedEquals([true, false, true]),
      );
    });

    test('notifs : loadNotifRead sans sauvegarde retourne null', () async {
      expect(await DemoPersistence.loadNotifRead(), isNull);
    });

    test('notifs : prefs en aller-retour', () async {
      await DemoPersistence.saveNotifPrefs({
        'systemEnabled': true,
        'toggles': {
          'Messages': true,
          'Alertes de recherche': false,
          'Offres Premium': true,
        },
      });

      final loaded = await DemoPersistence.loadNotifPrefs();
      expect(loaded, isNotNull);
      expect(loaded!['systemEnabled'], isTrue);
      final toggles = loaded['toggles'] as Map<String, dynamic>;
      expect(toggles['Messages'], isTrue);
      expect(toggles['Alertes de recherche'], isFalse);
      expect(toggles['Offres Premium'], isTrue);
    });

    test('localisation : true puis false en aller-retour', () async {
      await DemoPersistence.saveLocationEnabled(true);
      expect(await DemoPersistence.loadLocationEnabled(), isTrue);

      await DemoPersistence.saveLocationEnabled(false);
      expect(await DemoPersistence.loadLocationEnabled(), isFalse);
    });

    test('localisation : load sans sauvegarde retourne null', () async {
      expect(await DemoPersistence.loadLocationEnabled(), isNull);
    });

    test('mes annonces : save puis load retrouve entries[0]', () async {
      await DemoPersistence.saveMyListingsState({
        'entries': [
          {'id': 'villa-sabliere', 'status': 'archived'},
          {'id': 'appartement-batterie-iv', 'status': 'published'},
        ],
      });

      final loaded = await DemoPersistence.loadMyListingsState();
      expect(loaded, isNotNull);
      final entries = loaded!['entries'] as List<dynamic>;
      expect(entries, hasLength(2));
      final first = entries[0] as Map<String, dynamic>;
      expect(first['id'], 'villa-sabliere');
      expect(first['status'], 'archived');
      final second = entries[1] as Map<String, dynamic>;
      expect(second['id'], 'appartement-batterie-iv');
      expect(second['status'], 'published');
    });
  });
}

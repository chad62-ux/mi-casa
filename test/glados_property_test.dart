import 'package:flutter/material.dart';
import 'package:flutter_glados/flutter_glados.dart' hide expect;
import 'package:flutter_test/flutter_test.dart';

import 'package:oooo/core/models/user_profile.dart';
import 'package:oooo/core/state/favorites_controller.dart';
import 'package:oooo/features/messages/data/conversations.dart';
import 'package:oooo/features/publishing/domain/listing_draft.dart';

/// Tests basés sur les propriétés (flutter_glados) sur la logique pure
/// de l'application : formatage des prix, badges, favoris, initiales.
void main() {
  Glados<int>().test('formatPrice : aller-retour sans séparateur fautif', (n) {
    if (n < 0) return;
    final formatted = ListingDraft.formatPrice(n);
    expect(formatted.contains('.'), isFalse);
    expect(int.parse(formatted.replaceAll(' ', '')), n);
  });

  Glados<int>().test('unreadBadgeLabel : 99+ au-delà de 99, valeur sinon', (n) {
    final label = unreadBadgeLabel(n);
    if (n > 99) {
      expect(label, '99+');
    } else if (n >= 0) {
      expect(int.parse(label), n);
    } else {
      expect(label, startsWith('-'));
    }
  });

  Glados<String>(any.letterOrDigits).test(
    'FavoritesController : double bascule = retour à l’état initial',
    (id) {
      final controller = FavoritesController();
      controller.toggle(id);
      expect(controller.contains(id), isTrue);
      controller.toggle(id);
      expect(controller.contains(id), isFalse);
    },
  );

  Glados2<String, String>(any.letterOrDigits, any.letterOrDigits).test(
    'UserProfile.initials : deux lettres majuscules issues des mots',
    (first, second) {
      if (first.isEmpty || second.isEmpty) return;
      final profile = UserProfile(
        fullName: '$first $second',
        city: 'Libreville',
      );
      expect(profile.initials, hasLength(2));
      expect(profile.initials, profile.initials.toUpperCase());
      expect(profile.initials[0], first[0].toUpperCase());
      expect(profile.initials[1], second[0].toUpperCase());
    },
  );

  Glados3<String, int, String>(
    any.letterOrDigits,
    any.int,
    any.letterOrDigits,
  ).testWidgets('le texte généré est affiché tel quel', (
    tester,
    s,
    n,
    s2,
  ) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Text('$s$n$s2'))));
    expect(find.text('$s$n$s2'), findsOneWidget);
  });
}

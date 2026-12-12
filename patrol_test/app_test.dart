import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'package:oooo/app.dart';

/// Smoke test Patrol (E2E natif + widgets).
///
/// Exécution sur appareil/émulateur : `patrol test`
/// (le harnais natif Android/iOS est généré par `patrol develop`/`patrol build`).
void main() {
  patrolTest('splash vers onboarding vers bienvenue', (
    PatrolIntegrationTester $,
  ) async {
    await $.pumpWidget(const MiCasaApp());

    // Splash : la marque s'affiche.
    expect(find.text('MI CASA'), findsWidgets);

    await $.pump(const Duration(seconds: 3));
    await $.pumpAndSettle();

    // Onboarding : première slide puis passage direct.
    expect(find.text('Des biens vérifiés, partout au Gabon'), findsOneWidget);
    await $(find.text('Passer')).tap();
    await $.pumpAndSettle();

    // Écran Bienvenue : les entrées principales sont présentes.
    expect(
      find.byKey(const ValueKey('welcome_create_account')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('welcome_login')), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome_guest')), findsOneWidget);
  });

  patrolTest('connexion visiteur vers l’accueil', (
    PatrolIntegrationTester $,
  ) async {
    await $.pumpWidget(const MiCasaApp());
    await $.pump(const Duration(seconds: 3));
    await $.pumpAndSettle();

    await $(find.text('Passer')).tap();
    await $.pumpAndSettle();
    await $(find.text('Continuer en visiteur')).tap();
    await $.pumpAndSettle();

    // Coquille 5 onglets visible.
    expect(find.byKey(const ValueKey('nav_home')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav_search')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav_profile')), findsOneWidget);
  });
}

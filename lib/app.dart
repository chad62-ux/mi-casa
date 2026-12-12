import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/state/theme_controller.dart';
import 'core/theme/app_theme.dart';

/// Racine de l'application MI CASA.
class MiCasaApp extends StatefulWidget {
  const MiCasaApp({super.key});

  @override
  State<MiCasaApp> createState() => _MiCasaAppState();
}

class _MiCasaAppState extends State<MiCasaApp> {
  late final GoRouter _router = AppRouter.create();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) => MaterialApp.router(
        title: 'MI CASA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeController.instance.mode,
        routerConfig: _router,
        locale: const Locale('fr', 'GA'),
        supportedLocales: const [
          Locale('fr', 'GA'),
          Locale('fr'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}

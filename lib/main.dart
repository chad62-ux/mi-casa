import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';

Future<void> main() async {
  if (kDebugMode) {
    // Collecteur de logs pour Marionette (`get_logs`) : les `debugPrint`
    // de l'app sont relayés au collecteur en plus de la console.
    final logCollector = PrintLogCollector();
    MarionetteBinding.ensureInitialized(
      MarionetteConfiguration(logCollector: logCollector),
    );
    final defaultDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logCollector.addLog(message);
      defaultDebugPrint(message, wrapWidth: wrapWidth);
    };
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  // MI CASA se consulte en mode portrait (maquette Stitch dédiée).
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Crash reporting prêt à activer : définir SENTRY_DSN au build
  // (--dart-define=SENTRY_DSN=...) ; sans DSN, aucun envoi réseau.
  const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  if (sentryDsn.isNotEmpty) {
    await SentryFlutter.init(
      (options) => options.dsn = sentryDsn,
      appRunner: () => runApp(const MiCasaApp()),
    );
  } else {
    runApp(const MiCasaApp());
  }
}

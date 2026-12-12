// Applique un viewport mobile exact à l'instance Chrome lancée par Flutter.
//
// Chrome impose une largeur de fenêtre minimale (~500 px) : passer
// `--window-size=390,884` ne suffit pas pour les captures. Ce script utilise le
// Chrome DevTools Protocol pour forcer un viewport de 390 × 884.
//
// Usage : dart run scripts/mobile_viewport.dart <port-debug-chrome> [largeur] [hauteur]
// Exemple : dart run scripts/mobile_viewport.dart 33017 390 884
//
// Le processus reste volontairement vivant : l'override CDP est lié à la
// connexion WebSocket et disparaît si le script s'arrête.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      'Usage : dart run scripts/mobile_viewport.dart <port> [largeur] [hauteur]',
    );
    exit(64);
  }

  final debugPort = args[0];
  final width = args.length > 1 ? int.parse(args[1]) : 390;
  final height = args.length > 2 ? int.parse(args[2]) : 884;

  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.parse('http://127.0.0.1:$debugPort/json'),
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    final targets = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
    final page = targets.firstWhere(
      (target) => target['type'] == 'page',
      orElse: () => throw StateError('Aucune page Chrome trouvée'),
    );

    final socket = await WebSocket.connect(page['webSocketDebuggerUrl'] as String);
    socket.add(
      jsonEncode({
        'id': 1,
        'method': 'Emulation.setDeviceMetricsOverride',
        'params': {
          'width': width,
          'height': height,
          'deviceScaleFactor': 1,
          'mobile': true,
          'screenWidth': width,
          'screenHeight': height,
        },
      }),
    );
    socket.add(
      jsonEncode({
        'id': 2,
        'method': 'Emulation.setTouchEmulationEnabled',
        'params': {'enabled': true, 'maxTouchPoints': 5},
      }),
    );

    final applied = Completer<void>();
    socket.listen((raw) {
      final message = jsonDecode(raw as String) as Map<String, dynamic>;
      if (message['error'] != null) {
        stderr.writeln('Erreur CDP : ${message['error']}');
      }
      if (message['id'] == 1 && !applied.isCompleted) {
        applied.complete();
      }
    });

    await applied.future.timeout(const Duration(seconds: 5));
    stdout.writeln('Viewport ${width}x$height appliqué à ${page['url']}');

    // Conserve la connexion ouverte pour maintenir l'override.
    await socket.done;
  } finally {
    client.close(force: true);
  }
}

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Revient à l'écran précédent lorsqu'il existe, sinon ouvre [fallback].
///
/// Évite les impasses quand un écran est ouvert directement par deep link.
void popOrGo(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

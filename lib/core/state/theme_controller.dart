import 'package:flutter/material.dart';

/// Contrôleur global du thème de l'application.
///
/// Le thème sombre est préparé mais reste désactivé tant que l'ensemble des
/// surfaces n'utilise pas les couleurs du [ColorScheme] (les écrans existants
/// s'appuient encore sur des blancs explicites).
class ThemeController extends ChangeNotifier {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}

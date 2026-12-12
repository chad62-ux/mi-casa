import 'package:flutter/foundation.dart';

import '../analytics/analytics_service.dart';

/// Source de vérité des favoris pour toute la coquille d'accueil.
///
/// En attendant Supabase, l'état est conservé en mémoire et partagé entre
/// l'accueil, la recherche, les favoris et le profil.
class FavoritesController extends ChangeNotifier {
  FavoritesController({Iterable<String> initialIds = const []})
    : _ids = {...initialIds};

  final Set<String> _ids;

  int get count => _ids.length;

  bool contains(String id) => _ids.contains(id);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    if (_ids.contains(id)) {
      analytics.track('favorite_added', {'listing_id': id});
    }
    notifyListeners();
  }

  void remove(String id) {
    if (_ids.remove(id)) notifyListeners();
  }

  void clear() {
    if (_ids.isEmpty) return;
    _ids.clear();
    notifyListeners();
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persistance locale de démonstration (SharedPreferences).
///
/// Toutes les méthodes échouent en silence (retour null / no-op) si le
/// plugin est indisponible (tests sans mock, plateforme exotique) : l'app
/// retombe alors sur son état mémoire habituel.
class DemoPersistence {
  DemoPersistence._();

  static Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  // ── Favoris ──────────────────────────────────────────────────────────
  static Future<List<String>?> loadFavorites() async {
    final prefs = await _prefs();
    return prefs?.getStringList('micasa_favorites_ids');
  }

  static Future<void> saveFavorites(List<String> ids) async {
    final prefs = await _prefs();
    await prefs?.setStringList('micasa_favorites_ids', ids);
  }

  // ── Profil (JSON libre, structure définie par l'appelant) ────────────
  static Future<Map<String, dynamic>?> loadProfileJson() async {
    final prefs = await _prefs();
    final raw = prefs?.getString('micasa_profile_json');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveProfileJson(Map<String, dynamic> json) async {
    final prefs = await _prefs();
    await prefs?.setString('micasa_profile_json', jsonEncode(json));
  }

  // ── Mode vendeur ─────────────────────────────────────────────────────
  static Future<bool?> loadSellerMode() async {
    final prefs = await _prefs();
    return prefs?.getBool('micasa_seller_mode');
  }

  static Future<void> saveSellerMode(bool value) async {
    final prefs = await _prefs();
    await prefs?.setBool('micasa_seller_mode', value);
  }

  // ── Conversations (aperçus, non-lus, suppressions) ───────────────────
  static Future<Map<String, dynamic>?> loadConversationsState() async {
    return _loadJsonMap('micasa_conversations_state');
  }

  static Future<void> saveConversationsState(Map<String, dynamic> state) async {
    await _saveJson('micasa_conversations_state', state);
  }

  // ── Fils de discussion ───────────────────────────────────────────────
  static Future<List<dynamic>?> loadThread(String contactId) async {
    final decoded = await _loadJsonAny('micasa_thread_$contactId');
    return decoded is List ? decoded : null;
  }

  static Future<void> saveThread(
    String contactId,
    List<Map<String, dynamic>> messages,
  ) async {
    await _saveJson('micasa_thread_$contactId', messages);
  }

  static Future<void> deleteThread(String contactId) async {
    final prefs = await _prefs();
    await prefs?.remove('micasa_thread_$contactId');
  }

  // ── Utilisateurs bloqués ─────────────────────────────────────────────
  static Future<List<String>?> loadBlocked() async {
    final prefs = await _prefs();
    return prefs?.getStringList('micasa_blocked_names');
  }

  static Future<void> saveBlocked(List<String> names) async {
    final prefs = await _prefs();
    await prefs?.setStringList('micasa_blocked_names', names);
  }

  // ── Notifications (lecture + préférences) ────────────────────────────
  static Future<List<bool>?> loadNotifRead() async {
    final prefs = await _prefs();
    return prefs
        ?.getStringList('micasa_notif_read')
        ?.map((s) => s == '1')
        .toList();
  }

  static Future<void> saveNotifRead(List<bool> read) async {
    final prefs = await _prefs();
    await prefs?.setStringList(
      'micasa_notif_read',
      read.map((v) => v ? '1' : '0').toList(),
    );
  }

  static Future<Map<String, dynamic>?> loadNotifPrefs() async {
    return _loadJsonMap('micasa_notif_prefs');
  }

  static Future<void> saveNotifPrefs(Map<String, dynamic> prefsState) async {
    await _saveJson('micasa_notif_prefs', prefsState);
  }

  // ── Localisation (réglage démo) ──────────────────────────────────────
  static Future<bool?> loadLocationEnabled() async {
    final prefs = await _prefs();
    return prefs?.getBool('micasa_location_enabled');
  }

  static Future<void> saveLocationEnabled(bool value) async {
    final prefs = await _prefs();
    await prefs?.setBool('micasa_location_enabled', value);
  }

  // ── Mes annonces (statuts, suppressions, publications) ───────────────
  static Future<Map<String, dynamic>?> loadMyListingsState() async {
    return _loadJsonMap('micasa_my_listings_state');
  }

  static Future<void> saveMyListingsState(Map<String, dynamic> state) async {
    await _saveJson('micasa_my_listings_state', state);
  }

  // ── Helpers JSON ─────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> _loadJsonMap(String key) async {
    final decoded = await _loadJsonAny(key);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return null;
  }

  static Future<dynamic> _loadJsonAny(String key) async {
    final prefs = await _prefs();
    final raw = prefs?.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveJson(String key, Object value) async {
    final prefs = await _prefs();
    await prefs?.setString(key, jsonEncode(value));
  }
}

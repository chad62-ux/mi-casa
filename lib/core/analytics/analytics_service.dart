import 'package:flutter/foundation.dart';

/// Événements du funnel principal (plan §15) :
/// app_open, sign_up/login, search, listing_view, contact_click,
/// message_sent, favorite_added, listing_created, boost_purchased,
/// payment_failed, subscription_started.
///
/// En debug, les événements s'impriment dans la console ; en release,
/// ils sont ignorés tant qu'aucun collecteur (PostHog/Mixpanel/…) n'est
/// branché — l'interface reste la même pour les appelants.
abstract interface class AnalyticsService {
  void track(String event, [Map<String, Object?> properties = const {}]);
}

class DebugAnalyticsService implements AnalyticsService {
  const DebugAnalyticsService();

  @override
  void track(String event, [Map<String, Object?> properties = const {}]) {
    debugPrint('[analytics] $event $properties');
  }
}

class _NoopAnalyticsService implements AnalyticsService {
  const _NoopAnalyticsService();

  @override
  void track(String event, [Map<String, Object?> properties = const {}]) {}
}

final AnalyticsService analytics = kReleaseMode
    ? const _NoopAnalyticsService()
    : const DebugAnalyticsService();

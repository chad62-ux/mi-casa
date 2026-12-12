import 'listing_draft.dart';

/// Commission MI CASA prélevée sur les ventes conclues via la plateforme
/// (5 %, incluse dans les prix affichés — décision présentation nº10).
const double kPlatformCommissionRate = 0.05;

/// Formule de boost d'une annonce (maquette Stitch : « Booster mon annonce »).
class BoostPlan {
  const BoostPlan({
    required this.days,
    required this.price,
    required this.perDayLabel,
    this.popular = false,
  });

  final int days;
  final int price;
  final String perDayLabel;
  final bool popular;

  String get title => 'Boost $days jours';
  String get priceLabel => '${ListingDraft.formatPrice(price)} FCFA';

  static const plans = [
    BoostPlan(days: 7, price: 15000, perDayLabel: '2 140 FCFA / jour'),
    BoostPlan(
      days: 14,
      price: 25000,
      perDayLabel: '1 785 FCFA / jour',
      popular: true,
    ),
    BoostPlan(days: 30, price: 45000, perDayLabel: '1 500 FCFA / jour'),
  ];
}

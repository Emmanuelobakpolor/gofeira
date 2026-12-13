import '../models/shop_location.dart';

/// Frontend-only list of served states and areas. Replace with the
/// locations API.
class MockLocations {
  MockLocations._();

  static const states = [
    MarketState(
      label: 'Lagos',
      shortName: 'Lagos',
      areas: [
        MarketArea('Ikeja', 3),
        MarketArea('Lekki', 2),
        MarketArea('Yaba', 2),
        MarketArea('Surulere', 2),
      ],
    ),
    MarketState(
      label: 'Abuja (FCT)',
      shortName: 'Abuja',
      areas: [
        MarketArea('Wuse', 3),
        MarketArea('Garki', 2),
        MarketArea('Gwarinpa', 1),
      ],
    ),
    MarketState(
      label: 'Rivers',
      shortName: 'Rivers',
      areas: [MarketArea('Port Harcourt', 3), MarketArea('Obio-Akpor', 1)],
    ),
    MarketState(
      label: 'Oyo',
      shortName: 'Oyo',
      areas: [MarketArea('Ibadan', 3), MarketArea('Ogbomoso', 1)],
    ),
  ];

  static final initial = ShopLocation(
    state: states.first,
    area: states.first.areas.first,
  );

  /// Where "Use my current location" lands, until GPS is wired up.
  static final current = initial;
}

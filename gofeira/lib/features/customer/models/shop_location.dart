/// A city or area with markets Gofeira shops from.
class MarketArea {
  const MarketArea(this.name, this.markets);

  final String name;
  final int markets;

  String get marketsLabel => markets == 1 ? '1 market' : '$markets markets';
}

/// A state and the areas it covers.
class MarketState {
  const MarketState({
    required this.label,
    required this.shortName,
    required this.areas,
  });

  /// Chip label, e.g. "Abuja (FCT)".
  final String label;

  /// Used after the area, e.g. "Wuse, Abuja".
  final String shortName;
  final List<MarketArea> areas;
}

/// Where the customer is shopping from.
class ShopLocation {
  const ShopLocation({required this.state, required this.area});

  final MarketState state;
  final MarketArea area;

  /// "Ikeja, Lagos"
  String get label => '${area.name}, ${state.shortName}';

  @override
  bool operator ==(Object other) =>
      other is ShopLocation &&
      other.state.label == state.label &&
      other.area.name == area.name;

  @override
  int get hashCode => Object.hash(state.label, area.name);
}

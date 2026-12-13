import 'package:flutter/material.dart';

enum ShopMode { retail, wholesale }

enum ProductCategory {
  vegetables('Vegetables', 'Vegetable'),
  alreadyMade('Already Made', 'Platter'),
  grains('Grains', 'Grain'),
  pasta('Pasta & Noodles', 'Pasta'),
  proteins('Proteins', 'Protein'),
  oils('Oils', 'Oil');

  const ProductCategory(this.label, this.singular);

  /// Plural label used on the filter chips.
  final String label;

  /// Short label shown above the price on a product card.
  final String singular;
}

/// Where a product appears on the home screen.
enum HomeSection { hotDeals, foodPlatters, bulkStaples }

/// One pack size a retail product comes in, e.g. "Big · 5 kg".
class RetailSize {
  const RetailSize({
    required this.label,
    required this.unit,
    required this.price,
  });

  /// Chip label on the product page.
  final String label;

  /// e.g. "Bag · 5 kg".
  final String unit;
  final int price;
}

/// How a product is sold to everyday shoppers. [price] and [unit] describe
/// the default size; [sizes] lists every size when there is a choice.
class RetailOffer {
  const RetailOffer({
    required this.price,
    required this.unit,
    this.sizes = const [],
  });

  final int price;

  /// e.g. "Bag · 5 kg".
  final String unit;
  final List<RetailSize> sizes;

  /// Every size on offer, or just the default when there is no choice.
  List<RetailSize> get options => sizes.isEmpty
      ? [RetailSize(label: unit, unit: unit, price: price)]
      : sizes;

  int get defaultIndex {
    final index = options.indexWhere((s) => s.unit == unit && s.price == price);
    return index < 0 ? 0 : index;
  }
}

/// One price band in a wholesale offer. [maxQty] is null for the open-ended
/// top band; [pricePerUnit] is null when the band can't be bought.
class PriceTier {
  const PriceTier({required this.minQty, this.maxQty, this.pricePerUnit});

  final int minQty;
  final int? maxQty;
  final int? pricePerUnit;

  bool contains(int qty) => qty >= minQty && (maxQty == null || qty <= maxQty!);
}

/// How a product is sold in bulk.
class WholesaleOffer {
  const WholesaleOffer({
    required this.unitSingular,
    required this.unitPlural,
    required this.packSize,
    required this.minQty,
    required this.tiers,
    this.supplier = 'Lagos Bulk Traders',
  });

  /// Wholesaler fulfilling the order.
  final String supplier;
  final String unitSingular;
  final String unitPlural;

  /// e.g. "Bag · 50 kg".
  final String packSize;
  final int minQty;
  final List<PriceTier> tiers;

  /// Lowest quantity's price, shown on the card.
  int get startingPrice =>
      tiers.firstWhere((tier) => tier.pricePerUnit != null).pricePerUnit!;

  int? priceFor(int qty) {
    for (final tier in tiers) {
      if (tier.contains(qty)) return tier.pricePerUnit;
    }
    return null;
  }

  String unitFor(int qty) => qty == 1 ? unitSingular : unitPlural;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.art,
    required this.tint,
    required this.rating,
    this.retail,
    this.wholesale,
    this.retailSections = const {},
    this.wholesaleSections = const {},
    this.description = '',
    this.market = 'Ikeja Market',
    this.marketArea = 'Off Mile 2, Ikeja',
  });

  final String id;
  final String name;
  final ProductCategory category;

  /// Illustration name in `assets/illustrations/`. Stands in until product
  /// photos come from the API.
  final String art;
  final Color tint;
  final double rating;

  final RetailOffer? retail;
  final WholesaleOffer? wholesale;
  final Set<HomeSection> retailSections;
  final Set<HomeSection> wholesaleSections;
  final String description;

  /// Market the retail order is picked from.
  final String market;
  final String marketArea;

  bool availableIn(ShopMode mode) =>
      mode == ShopMode.retail ? retail != null : wholesale != null;

  Set<HomeSection> sectionsFor(ShopMode mode) =>
      mode == ShopMode.retail ? retailSections : wholesaleSections;
}

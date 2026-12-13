import 'package:flutter/material.dart';

import '../models/product.dart';

/// Frontend-only catalogue. Replace with the products API.
class MockCatalog {
  MockCatalog._();

  static const _hot = {HomeSection.hotDeals};
  static const _platter = {HomeSection.foodPlatters};
  static const _bulk = {HomeSection.bulkStaples};
  static const _hotAndBulk = {HomeSection.hotDeals, HomeSection.bulkStaples};

  static const List<Product> products = [
    Product(
      id: 'rice',
      name: 'Premium Grain Rice',
      category: ProductCategory.grains,
      art: 'rice_bag',
      description:
          'Premium-quality long grain rice. Stone-free, naturally wholesome and fluffy — perfect for jollof, fried rice and everyday meals.',
      tint: Color(0xFFF3EFE6),
      rating: 4.8,
      retail: RetailOffer(
        price: 25590,
        unit: 'Bag · 5 kg',
        sizes: [
          RetailSize(label: 'Small · 1 kg', unit: 'Bag · 1 kg', price: 5400),
          RetailSize(label: 'Big · 5 kg', unit: 'Bag · 5 kg', price: 25590),
          RetailSize(label: 'Large · 8 kg', unit: 'Bag · 8 kg', price: 39900),
        ],
      ),
      retailSections: _hot,
      wholesale: WholesaleOffer(
        unitSingular: 'bag',
        unitPlural: 'bags',
        packSize: 'Bag · 50 kg',
        supplier: "Ade's Grains & More",
        minQty: 5,
        tiers: [
          PriceTier(minQty: 1, maxQty: 4),
          PriceTier(minQty: 5, maxQty: 19, pricePerUnit: 36500),
          PriceTier(minQty: 20, pricePerUnit: 35000),
        ],
      ),
      wholesaleSections: _hotAndBulk,
    ),
    Product(
      id: 'spaghetti',
      name: 'Spaghetti',
      category: ProductCategory.pasta,
      art: 'spaghetti',
      description:
          'Durum wheat spaghetti that cooks firm in 10 minutes. A pantry staple for quick family meals.',
      tint: Color(0xFFFCEDE4),
      rating: 4.6,
      retail: RetailOffer(price: 17400, unit: 'Carton · 20 packs'),
      retailSections: _hot,
      wholesale: WholesaleOffer(
        unitSingular: 'carton',
        unitPlural: 'cartons',
        packSize: 'Carton · 20 packs',
        minQty: 5,
        tiers: [
          PriceTier(minQty: 1, maxQty: 4),
          PriceTier(minQty: 5, maxQty: 29, pricePerUnit: 15900),
          PriceTier(minQty: 30, pricePerUnit: 15200),
        ],
      ),
      wholesaleSections: _hot,
    ),
    Product(
      id: 'noodles',
      name: 'Indomie Chicken',
      category: ProductCategory.pasta,
      art: 'noodles',
      description:
          'Chicken-flavoured instant noodles, ready in 3 minutes. Each pack comes with seasoning and chilli.',
      tint: Color(0xFFFFF4D6),
      rating: 4.7,
      retail: RetailOffer(price: 5590, unit: 'Pack · 5 x 70 g'),
      retailSections: _hot,
      wholesale: WholesaleOffer(
        unitSingular: 'carton',
        unitPlural: 'cartons',
        packSize: 'Carton · 40 packs',
        minQty: 3,
        tiers: [
          PriceTier(minQty: 1, maxQty: 2),
          PriceTier(minQty: 3, maxQty: 19, pricePerUnit: 21000),
          PriceTier(minQty: 20, pricePerUnit: 20200),
        ],
      ),
      wholesaleSections: _hot,
    ),
    Product(
      id: 'tomatoes',
      name: 'Fresh Tomatoes',
      category: ProductCategory.vegetables,
      art: 'tomato',
      description:
          'Firm, ripe Roma tomatoes picked this morning. Great for stews, sauces and salads.',
      tint: Color(0xFFFDE8E6),
      rating: 4.5,
      retail: RetailOffer(
        price: 4200,
        unit: 'Basket · 2 kg',
        sizes: [
          RetailSize(label: 'Small · 1 kg', unit: 'Basket · 1 kg', price: 2200),
          RetailSize(
            label: 'Basket · 2 kg',
            unit: 'Basket · 2 kg',
            price: 4200,
          ),
          RetailSize(label: 'Big · 5 kg', unit: 'Basket · 5 kg', price: 9800),
        ],
      ),
      retailSections: _hot,
      wholesale: WholesaleOffer(
        unitSingular: 'crate',
        unitPlural: 'crates',
        packSize: 'Crate · 25 kg',
        supplier: 'Mile 12 Produce Hub',
        minQty: 2,
        tiers: [
          PriceTier(minQty: 1, maxQty: 1),
          PriceTier(minQty: 2, maxQty: 9, pricePerUnit: 42000),
          PriceTier(minQty: 10, pricePerUnit: 39500),
        ],
      ),
      wholesaleSections: _hotAndBulk,
    ),
    Product(
      id: 'yam',
      name: 'Abuja Yam',
      category: ProductCategory.vegetables,
      art: 'yam',
      description:
          'Smooth, starchy Abuja yam tubers. Perfect for pounding, frying or porridge.',
      tint: Color(0xFFF4ECE3),
      rating: 4.4,
      retail: RetailOffer(price: 6500, unit: '2 tubers'),
      wholesale: WholesaleOffer(
        unitSingular: 'set',
        unitPlural: 'sets',
        packSize: 'Set · 100 tubers',
        minQty: 2,
        tiers: [
          PriceTier(minQty: 1, maxQty: 1),
          PriceTier(minQty: 2, maxQty: 9, pricePerUnit: 280000),
          PriceTier(minQty: 10, pricePerUnit: 265000),
        ],
      ),
      wholesaleSections: _bulk,
    ),
    Product(
      id: 'pepper',
      name: 'Scotch Bonnet Pepper',
      category: ProductCategory.vegetables,
      art: 'pepper',
      description:
          'Hot and fragrant scotch bonnet (ata rodo). A little goes a long way in stews and pepper soup.',
      tint: Color(0xFFFDE6E1),
      rating: 4.6,
      retail: RetailOffer(
        price: 2800,
        unit: 'Basket · 1 kg',
        sizes: [
          RetailSize(
            label: 'Small · 500 g',
            unit: 'Basket · 500 g',
            price: 1500,
          ),
          RetailSize(
            label: 'Basket · 1 kg',
            unit: 'Basket · 1 kg',
            price: 2800,
          ),
        ],
      ),
      retailSections: _hot,
    ),
    Product(
      id: 'onions',
      name: 'Red Onions',
      category: ProductCategory.vegetables,
      art: 'onion',
      description:
          'Crisp red onions with a sharp, sweet bite. Stores well for weeks in a cool, dry place.',
      tint: Color(0xFFF6E9F0),
      rating: 4.3,
      retail: RetailOffer(
        price: 3500,
        unit: 'Bag · 2 kg',
        sizes: [
          RetailSize(label: 'Small · 1 kg', unit: 'Bag · 1 kg', price: 1900),
          RetailSize(label: 'Bag · 2 kg', unit: 'Bag · 2 kg', price: 3500),
          RetailSize(label: 'Big · 5 kg', unit: 'Bag · 5 kg', price: 8200),
        ],
      ),
      wholesale: WholesaleOffer(
        unitSingular: 'bag',
        unitPlural: 'bags',
        packSize: 'Bag · 100 kg',
        minQty: 2,
        tiers: [
          PriceTier(minQty: 1, maxQty: 1),
          PriceTier(minQty: 2, maxQty: 9, pricePerUnit: 125000),
          PriceTier(minQty: 10, pricePerUnit: 118000),
        ],
      ),
      wholesaleSections: _bulk,
    ),
    Product(
      id: 'beans',
      name: 'Honey Beans',
      category: ProductCategory.grains,
      art: 'beans',
      description:
          'Sweet honey beans (oloyin), sorted and stone-free. Ideal for ewa agoyin, moi moi and porridge.',
      tint: Color(0xFFF3ECE4),
      rating: 4.5,
      retail: RetailOffer(
        price: 9800,
        unit: 'Bag · 4 kg',
        sizes: [
          RetailSize(label: 'Small · 2 kg', unit: 'Bag · 2 kg', price: 5100),
          RetailSize(label: 'Bag · 4 kg', unit: 'Bag · 4 kg', price: 9800),
        ],
      ),
      wholesale: WholesaleOffer(
        unitSingular: 'bag',
        unitPlural: 'bags',
        packSize: 'Bag · 50 kg',
        minQty: 3,
        tiers: [
          PriceTier(minQty: 1, maxQty: 2),
          PriceTier(minQty: 3, maxQty: 14, pricePerUnit: 98000),
          PriceTier(minQty: 15, pricePerUnit: 94500),
        ],
      ),
      wholesaleSections: _bulk,
    ),
    Product(
      id: 'palm-oil',
      name: 'Red Palm Oil',
      category: ProductCategory.oils,
      art: 'palm_oil',
      description:
          'Unadulterated red palm oil pressed in small batches. Rich colour and flavour for native soups.',
      tint: Color(0xFFFFEEDB),
      rating: 4.7,
      retail: RetailOffer(
        price: 7200,
        unit: 'Bottle · 3 L',
        sizes: [
          RetailSize(label: 'Small · 1 L', unit: 'Bottle · 1 L', price: 2600),
          RetailSize(label: 'Medium · 3 L', unit: 'Bottle · 3 L', price: 7200),
          RetailSize(label: 'Large · 5 L', unit: 'Keg · 5 L', price: 11500),
        ],
      ),
      wholesale: WholesaleOffer(
        unitSingular: 'keg',
        unitPlural: 'kegs',
        packSize: 'Keg · 25 L',
        minQty: 2,
        tiers: [
          PriceTier(minQty: 1, maxQty: 1),
          PriceTier(minQty: 2, maxQty: 9, pricePerUnit: 52000),
          PriceTier(minQty: 10, pricePerUnit: 49500),
        ],
      ),
      wholesaleSections: _hot,
    ),
    Product(
      id: 'eggs',
      name: 'Farm Fresh Eggs',
      category: ProductCategory.proteins,
      art: 'eggs',
      description:
          'Fresh farm eggs from free-range layers, delivered in a protective crate.',
      tint: Color(0xFFFFF7E8),
      rating: 4.8,
      retail: RetailOffer(price: 5900, unit: 'Crate · 30 eggs'),
      wholesale: WholesaleOffer(
        unitSingular: 'crate',
        unitPlural: 'crates',
        packSize: 'Crate · 30 eggs',
        minQty: 10,
        tiers: [
          PriceTier(minQty: 1, maxQty: 9),
          PriceTier(minQty: 10, maxQty: 49, pricePerUnit: 5300),
          PriceTier(minQty: 50, pricePerUnit: 5050),
        ],
      ),
      wholesaleSections: _bulk,
    ),
    Product(
      id: 'chicken',
      name: 'Frozen Whole Chicken',
      category: ProductCategory.proteins,
      art: 'chicken',
      description:
          'Cleaned and dressed whole chicken, kept frozen from farm to door.',
      tint: Color(0xFFFBEBE2),
      rating: 4.5,
      retail: RetailOffer(price: 11500, unit: '1 bird · 1.8 kg'),
    ),
    Product(
      id: 'jollof-platter',
      name: 'Jollof Rice & Chicken',
      category: ProductCategory.alreadyMade,
      art: 'jollof',
      description:
          'Smoky party jollof with fried chicken, dodo and coleslaw. Cooked fresh on the day of delivery.',
      tint: Color(0xFFFDE9DD),
      rating: 4.9,
      retail: RetailOffer(price: 25590, unit: '1 Platter · Serves 4'),
      retailSections: _platter,
    ),
    Product(
      id: 'native-platter',
      name: 'Native Soup Platter',
      category: ProductCategory.alreadyMade,
      art: 'native_soup',
      description:
          'Rich egusi soup with assorted meat, served with pounded yam. Serves 4 hungry people.',
      tint: Color(0xFFF7EDDF),
      rating: 4.7,
      retail: RetailOffer(price: 25590, unit: '1 Platter · Serves 4'),
      retailSections: _platter,
    ),
    Product(
      id: 'small-chops',
      name: 'Small Chops Box',
      category: ProductCategory.alreadyMade,
      art: 'small_chops',
      description:
          'Puff-puff, samosa, spring rolls and peppered gizzard — a crowd-pleasing box for any event.',
      tint: Color(0xFFFFF0DE),
      rating: 4.8,
      retail: RetailOffer(price: 17400, unit: '1 Box · 30 pieces'),
      retailSections: _platter,
    ),
    Product(
      id: 'grills-platter',
      name: 'Grills & Plantain',
      category: ProductCategory.alreadyMade,
      art: 'grills',
      description:
          'Spicy suya skewers with grilled plantain and onion rings. Best enjoyed warm.',
      tint: Color(0xFFF9E6DE),
      rating: 4.6,
      retail: RetailOffer(price: 21000, unit: '1 Platter · Serves 3'),
      retailSections: _platter,
    ),
  ];

  static Product byId(String id) => products.firstWhere((p) => p.id == id);
}

import 'package:flutter/widgets.dart';

import '../data/mock_locations.dart';
import '../models/delivery_schedule.dart';
import '../models/placed_order.dart';
import '../models/product.dart';
import '../models/shop_location.dart';

class CartLine {
  CartLine({
    required this.product,
    required this.mode,
    required this.qty,
    this.size,
    this.cleanAndPackage = true,
  });

  final Product product;
  final ShopMode mode;
  int qty;

  /// Chosen retail size. Null for wholesale lines.
  final RetailSize? size;

  /// Whether this item is washed, sorted and packed at checkout.
  bool cleanAndPackage;

  String get key => lineKey(product, mode, size);

  static String lineKey(Product product, ShopMode mode, RetailSize? size) =>
      '${mode.name}:${product.id}:${size?.unit ?? ''}';

  bool get isWholesale => mode == ShopMode.wholesale;

  /// Price of one unit at the current quantity. Wholesale lines below the
  /// minimum are priced at the first available tier.
  int get unitPrice {
    if (!isWholesale) return size!.price;
    final offer = product.wholesale!;
    return offer.priceFor(qty) ?? offer.startingPrice;
  }

  int get total => unitPrice * qty;

  bool get meetsMinimum => !isWholesale || qty >= product.wholesale!.minQty;

  /// Units still needed to reach the wholesale minimum.
  int get shortBy => meetsMinimum ? 0 : product.wholesale!.minQty - qty;

  CartLine copy() => CartLine(
    product: product,
    mode: mode,
    qty: qty,
    size: size,
    cleanAndPackage: cleanAndPackage,
  );
}

/// What a mode switch changed, so it can be undone.
class ModeSwitch {
  const ModeSwitch({required this.previousMode, required this.clearedLines});

  final ShopMode? previousMode;
  final List<CartLine> clearedLines;
}

/// In-memory shopping state for the customer app: chosen mode, cart,
/// delivery schedule, saved items, location and placed orders. Frontend
/// only; nothing is persisted between launches yet.
class ShopController extends ChangeNotifier {
  static const deliveryFee = 1500;

  ShopMode? _mode;
  bool _modePromptShown = false;
  final Map<String, CartLine> _cart = {};
  final Set<String> _saved = {};
  DeliverySchedule? _schedule;
  ShopLocation _location = MockLocations.initial;
  final List<PlacedOrder> _orders = [];

  /// Null until the shopper picks Retail or Wholesale.
  ShopMode? get mode => _mode;

  /// Mode used to render the catalogue before a choice is made.
  ShopMode get effectiveMode => _mode ?? ShopMode.retail;

  bool get modePromptShown => _modePromptShown;

  List<CartLine> get cartLines => List.unmodifiable(_cart.values);
  int get cartCount => _cart.length;
  bool get cartIsEmpty => _cart.isEmpty;

  /// Mode of the items in the cart, or null when it is empty.
  ShopMode? get cartMode => _cart.isEmpty ? null : _cart.values.first.mode;

  int get subtotal => _cart.values.fold(0, (sum, line) => sum + line.total);
  int get deliveryCharge => _cart.isEmpty ? 0 : deliveryFee;
  int get total => subtotal + deliveryCharge;

  /// First wholesale line under its minimum order, if any.
  CartLine? get lineBelowMinimum {
    for (final line in _cart.values) {
      if (!line.meetsMinimum) return line;
    }
    return null;
  }

  /// Null means "as soon as possible".
  DeliverySchedule? get schedule => _schedule;

  bool isSaved(Product product) => _saved.contains(product.id);

  /// Saved product ids, oldest first.
  List<String> get savedIds => List.unmodifiable(_saved);

  ShopLocation get location => _location;

  /// Newest first.
  List<PlacedOrder> get orders => List.unmodifiable(_orders.reversed);

  void setMode(ShopMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }

  /// Changes mode. Items from the other mode are cleared, because retail and
  /// wholesale prices and quantities don't carry over.
  ModeSwitch switchMode(ShopMode mode) {
    final change = ModeSwitch(
      previousMode: _mode,
      clearedLines: cartMode != null && cartMode != mode
          ? [for (final line in _cart.values) line.copy()]
          : const [],
    );
    if (change.clearedLines.isNotEmpty) _cart.clear();
    _mode = mode;
    notifyListeners();
    return change;
  }

  void undoSwitch(ModeSwitch change) {
    if (change.previousMode != null) _mode = change.previousMode;
    if (change.clearedLines.isNotEmpty) {
      _cart
        ..clear()
        ..addEntries(change.clearedLines.map((l) => MapEntry(l.key, l)));
    }
    notifyListeners();
  }

  void markModePromptShown() => _modePromptShown = true;

  void toggleSaved(Product product) {
    if (!_saved.remove(product.id)) _saved.add(product.id);
    notifyListeners();
  }

  void addToCart(Product product, ShopMode mode, int qty, {RetailSize? size}) {
    final retailSize = mode == ShopMode.retail
        ? size ?? product.retail!.options[product.retail!.defaultIndex]
        : null;
    final key = CartLine.lineKey(product, mode, retailSize);
    final line = _cart[key];
    if (line == null) {
      _cart[key] = CartLine(
        product: product,
        mode: mode,
        qty: qty,
        size: retailSize,
      );
    } else {
      line.qty += qty;
    }
    notifyListeners();
  }

  void setQty(CartLine line, int qty) {
    final existing = _cart[line.key];
    if (existing == null || qty < 1) return;
    existing.qty = qty;
    notifyListeners();
  }

  void removeLine(CartLine line) {
    if (_cart.remove(line.key) != null) notifyListeners();
  }

  void setCleanAndPackage(CartLine line, bool value) {
    final existing = _cart[line.key];
    if (existing == null) return;
    existing.cleanAndPackage = value;
    notifyListeners();
  }

  void setSchedule(DeliverySchedule? schedule) {
    _schedule = schedule;
    notifyListeners();
  }

  void setLocation(ShopLocation location) {
    if (_location == location) return;
    _location = location;
    notifyListeners();
  }

  /// Records [order] and empties the basket.
  void completeOrder(PlacedOrder order) {
    _orders.add(order);
    _cart.clear();
    _schedule = null;
    notifyListeners();
  }
}

/// Makes the [ShopController] available to the customer screens.
class ShopScope extends InheritedNotifier<ShopController> {
  const ShopScope({
    super.key,
    required ShopController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Rebuilds the caller when shop state changes.
  static ShopController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShopScope>()!.notifier!;

  /// Reads the controller without subscribing, for use in callbacks.
  static ShopController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShopScope>()!.notifier!;
}

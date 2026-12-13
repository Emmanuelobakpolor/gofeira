import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../../core/utils/dates.dart';
import '../models/checkout_options.dart';
import '../models/placed_order.dart';
import '../state/shop_controller.dart';

/// Choices made while checking out. Lives only as long as the checkout
/// screen.
class CheckoutDraft extends ChangeNotifier {
  Preparation preparation = Preparation.cleanAndPackage;
  Cooking cooking = Cooking.none;

  // Cook for me
  String dish = cookDishes.first;
  int servings = 4;
  final cookNotes = TextEditingController();

  // Book a chef
  DateTime chefDay = dateOnly(DateTime.now()).add(const Duration(days: 1));
  int chefHour = chefArrivalHours[1];
  int guests = 4;
  final chefRequest = TextEditingController();

  // Delivery
  final riderNote = TextEditingController();

  // Pay
  PaymentMethod payment = PaymentMethod.savedCard;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  /// Cleaning fee for the items switched on in the per-item sheet.
  int preparationFee(ShopController shop) {
    if (preparation != Preparation.cleanAndPackage) return 0;
    final items = shop.cartLines.where((l) => l.cleanAndPackage).length;
    return items * CheckoutFees.cleaningPerItem;
  }

  int total(ShopController shop) =>
      shop.total + preparationFee(shop) + cooking.fee;

  /// "Jollof rice, 4 servings" or "Sat 24 Oct, 4 PM · 4 guests".
  String get cookingSummary => switch (cooking) {
    Cooking.none => '',
    Cooking.cookForMe =>
      '${dish == 'Other' ? 'Your dish' : dish}, $servings servings',
    Cooking.bookChef =>
      '${shortDate(chefDay)}, ${hourLabel(chefHour)} · $guests guests',
  };

  /// The order as placed, with a tracker that lists only the services
  /// chosen here.
  PlacedOrder buildOrder(ShopController shop) {
    final random = Random();
    final sources = {
      for (final line in shop.cartLines)
        line.isWholesale
            ? line.product.wholesale!.supplier
            : line.product.market,
    }.toList();
    final sentTo = sources.length == 1
        ? sources.single
        : '${sources.take(sources.length - 1).join(', ')} and ${sources.last}';

    return PlacedOrder(
      number: 'GF-${10000 + random.nextInt(90000)}',
      placedAt: DateTime.now(),
      lines: [for (final line in shop.cartLines) line.copy()],
      total: total(shop),
      arrival: shop.schedule?.label ?? 'in about 2 hrs',
      deliveryCode: '${10000 + random.nextInt(90000)}',
      stages: [
        OrderStage('Order confirmed', 'We’ve sent it to $sentTo'),
        if (preparationFee(shop) > 0)
          const OrderStage('Cleaning & packing', 'Getting your items ready')
        else
          const OrderStage('Packing', 'Getting your items ready'),
        if (cooking == Cooking.cookForMe)
          OrderStage(
            'Cooking',
            '${dish == 'Other' ? 'Your dish' : dish} for $servings, '
                'cooked fresh',
          ),
        const OrderStage('Out for delivery', 'Your rider will call on arrival'),
        if (cooking == Cooking.bookChef)
          OrderStage(
            'Chef visit',
            'Your chef arrives ${shortDate(chefDay)}, ${hourLabel(chefHour)}',
          ),
      ],
    );
  }

  @override
  void dispose() {
    cookNotes.dispose();
    chefRequest.dispose();
    riderNote.dispose();
    super.dispose();
  }
}

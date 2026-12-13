/// How items are readied before delivery.
enum Preparation { cleanAndPackage, asReceived }

/// Optional cooking add-on.
enum Cooking {
  none(0),
  cookForMe(2500),
  bookChef(5000);

  const Cooking(this.fee);

  final int fee;
}

enum PaymentMethod {
  /// The card saved on the account.
  savedCard,

  /// A card entered on the payment gateway page.
  newCard,

  /// Not available yet; shown as "Coming soon".
  transfer,
}

/// A card saved on the customer's account.
class SavedCard {
  const SavedCard({required this.brand, required this.last4});

  final String brand;
  final String last4;

  /// "Card — 4242"
  String get label => 'Card — $last4';
}

class CheckoutFees {
  CheckoutFees._();

  /// Washing, sorting and packing, per item.
  static const cleaningPerItem = 250;
}

/// Dishes offered by "Cook for me".
const cookDishes = ['Jollof rice', 'Tomato stew', 'Fried rice', 'Other'];

/// Hours a chef can arrive (24h clock).
const chefArrivalHours = [14, 16, 18, 20];

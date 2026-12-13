import '../state/shop_controller.dart';

/// One step on the order tracker, e.g. "Cleaning & packing".
class OrderStage {
  const OrderStage(this.title, this.detail);

  final String title;
  final String detail;
}

/// An order after payment. Frontend only: its progress never advances.
class PlacedOrder {
  const PlacedOrder({
    required this.number,
    required this.placedAt,
    required this.lines,
    required this.total,
    required this.arrival,
    required this.deliveryCode,
    required this.stages,
    this.currentStage = 1,
  });

  /// e.g. "GF-20481".
  final String number;
  final DateTime placedAt;
  final List<CartLine> lines;
  final int total;

  /// "Sat 24 Oct, 12–2 PM" or "in about 2 hrs".
  final String arrival;

  /// Shown to the rider on arrival.
  final String deliveryCode;

  /// Only the services the customer chose, in order.
  final List<OrderStage> stages;
  final int currentStage;

  int get itemCount => lines.length;

  OrderStage get status => stages[currentStage];
}

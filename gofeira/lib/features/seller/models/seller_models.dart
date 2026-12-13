enum OrderStatus { newOrder, preparing, ready, delivered, declined }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.newOrder => 'New',
    OrderStatus.preparing => 'Preparing',
    OrderStatus.ready => 'Ready',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.declined => 'Declined',
  };
}

class OrderLine {
  const OrderLine(this.name, this.quantity, this.unitPrice);

  final String name;

  /// "2 crates"
  final String quantity;

  /// Price for the whole line in naira.
  final int unitPrice;
}

class SellerOrder {
  const SellerOrder({
    required this.id,
    required this.buyer,
    required this.phone,
    required this.area,
    required this.window,
    required this.placed,
    required this.lines,
    required this.status,
  });

  final String id;
  final String buyer;
  final String phone;
  final String area;

  /// Delivery window, e.g. "Today, 11:00 – 12:00".
  final String window;
  final String placed;
  final List<OrderLine> lines;
  final OrderStatus status;

  int get subtotal => lines.fold(0, (s, l) => s + l.unitPrice);

  /// Gofeira keeps 5% of the goods value.
  int get fee => (subtotal * 0.05).round();
  int get payout => subtotal - fee;

  SellerOrder withStatus(OrderStatus s) => SellerOrder(
    id: id,
    buyer: buyer,
    phone: phone,
    area: area,
    window: window,
    placed: placed,
    lines: lines,
    status: s,
  );
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.price,
    required this.stock,
    this.listed = true,
    this.description = '',
    this.illustration = 'crate',
  });

  final String id;
  final String name;
  final String category;
  final String unit;
  final int price;
  final int stock;
  final bool listed;
  final String description;
  final String illustration;

  bool get lowStock => stock > 0 && stock <= 5;
  bool get outOfStock => stock == 0;

  Product copyWith({
    String? name,
    String? category,
    String? unit,
    int? price,
    int? stock,
    bool? listed,
    String? description,
  }) => Product(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    unit: unit ?? this.unit,
    price: price ?? this.price,
    stock: stock ?? this.stock,
    listed: listed ?? this.listed,
    description: description ?? this.description,
    illustration: illustration,
  );
}

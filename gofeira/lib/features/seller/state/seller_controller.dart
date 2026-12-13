import 'package:flutter/widgets.dart';

import '../models/seller_models.dart';

/// Where a seller's application stands.
enum SellerStatus { onboarding, underReview, approved }

/// In-memory seller account. Frontend only; nothing is sent or persisted.
class SellerController extends ChangeNotifier {
  String ownerName = '';
  String businessName = '';
  String email = '';
  String phone = '';
  String market = '';
  final Set<String> categories = {};
  String bank = '';
  String accountNumber = '';
  SellerStatus _status = SellerStatus.onboarding;

  List<SellerOrder> _orders = [
    const SellerOrder(
      id: '#GF-20481',
      buyer: 'Tade Bakare',
      phone: '+234 802 555 0147',
      area: 'Ikeja',
      window: 'Today, 11:00 – 12:00',
      placed: '9 min ago',
      status: OrderStatus.newOrder,
      lines: [
        OrderLine('Fresh tomatoes', '2 crates', 28000),
        OrderLine('Red peppers', '1 basket', 10000),
      ],
    ),
    const SellerOrder(
      id: '#GF-20480',
      buyer: 'Chinedu Okoro',
      phone: '+234 803 555 0199',
      area: 'Yaba',
      window: 'Today, 12:00 – 13:00',
      placed: '22 min ago',
      status: OrderStatus.newOrder,
      lines: [OrderLine('Onions', '20 kg', 24000)],
    ),
    const SellerOrder(
      id: '#GF-20479',
      buyer: 'Ngozi Eze',
      phone: '+234 805 555 0123',
      area: 'Surulere',
      window: 'Today, 10:00 – 11:00',
      placed: '1 hr ago',
      status: OrderStatus.preparing,
      lines: [OrderLine('Onions', '10 kg', 14500)],
    ),
    const SellerOrder(
      id: '#GF-20475',
      buyer: 'Samuel Obi',
      phone: '+234 807 555 0111',
      area: 'Ketu',
      window: 'Today, 09:00 – 10:00',
      placed: '2 hrs ago',
      status: OrderStatus.ready,
      lines: [OrderLine('Red peppers', '1 basket', 9800)],
    ),
    const SellerOrder(
      id: '#GF-20470',
      buyer: 'Amaka Dike',
      phone: '+234 809 555 0177',
      area: 'Lekki',
      window: 'Yesterday, 16:00 – 17:00',
      placed: 'Yesterday',
      status: OrderStatus.delivered,
      lines: [OrderLine('Fresh tomatoes', '5 kg', 7500)],
    ),
  ];

  List<Product> _products = [
    const Product(
      id: 'p1',
      name: 'Fresh tomatoes',
      category: 'Tomatoes',
      unit: 'crate',
      price: 14000,
      stock: 4,
      description: 'Firm, ripe Roma tomatoes picked this morning.',
      illustration: 'tomato',
    ),
    const Product(
      id: 'p2',
      name: 'Red peppers (tatashe)',
      category: 'Peppers',
      unit: 'basket',
      price: 10000,
      stock: 2,
      description: 'Sweet red peppers, sorted by size.',
      illustration: 'pepper',
    ),
    const Product(
      id: 'p3',
      name: 'Onions',
      category: 'Onions',
      unit: 'kg',
      price: 1200,
      stock: 12,
      description: 'Dry, well-cured onions.',
      illustration: 'onion',
    ),
    const Product(
      id: 'p4',
      name: 'Yam tubers',
      category: 'Yams',
      unit: 'tuber',
      price: 3500,
      stock: 40,
      illustration: 'yam',
    ),
    const Product(
      id: 'p5',
      name: 'Palm oil (5 L)',
      category: 'Palm oil',
      unit: 'keg',
      price: 18000,
      stock: 0,
      listed: false,
      illustration: 'palm_oil',
    ),
  ];

  List<SellerOrder> get orders => List.unmodifiable(_orders);
  List<Product> get products => List.unmodifiable(_products);

  int get ordersNeedingAction =>
      _orders.where((o) => o.status == OrderStatus.newOrder).length;

  SellerOrder? orderById(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  void setOrderStatus(String id, OrderStatus status) {
    _orders = [for (final o in _orders) o.id == id ? o.withStatus(status) : o];
    notifyListeners();
  }

  /// Replaces the product with the same id, or adds it.
  void saveProduct(Product product) {
    final exists = _products.any((p) => p.id == product.id);
    _products = exists
        ? [for (final p in _products) p.id == product.id ? product : p]
        : [..._products, product];
    notifyListeners();
  }

  void setListed(String id, bool listed) {
    _products = [
      for (final p in _products) p.id == id ? p.copyWith(listed: listed) : p,
    ];
    notifyListeners();
  }

  SellerStatus get status => _status;
  String get firstName =>
      ownerName.trim().isEmpty ? 'there' : ownerName.trim().split(' ').first;

  void register({
    required String owner,
    required String business,
    required String email,
    required String phone,
  }) {
    ownerName = owner;
    businessName = business;
    this.email = email;
    this.phone = phone;
    _status = SellerStatus.onboarding;
    notifyListeners();
  }

  void saveStore({required String market, required Set<String> categories}) {
    this.market = market;
    this.categories
      ..clear()
      ..addAll(categories);
    notifyListeners();
  }

  void submitForReview({required String bank, required String account}) {
    this.bank = bank;
    accountNumber = account;
    _status = SellerStatus.underReview;
    notifyListeners();
  }

  /// Frontend only: the next status check approves.
  bool checkStatus() {
    final changed = _status == SellerStatus.underReview;
    if (changed) _status = SellerStatus.approved;
    notifyListeners();
    return changed;
  }

  /// Frontend only: any sign in lands on an approved demo store.
  void signIn() {
    if (ownerName.isEmpty) {
      ownerName = 'Kemi Adeyemi';
      businessName = 'Mama T’s Fresh Produce';
      email = 'kemi@mamats.example.com';
      phone = '803 456 7801';
      market = 'Mile 12 Market';
      categories.addAll(['Tomatoes', 'Peppers', 'Onions']);
      _status = SellerStatus.approved;
    }
    notifyListeners();
  }

  void signOut() => notifyListeners();
}

class SellerScope extends InheritedNotifier<SellerController> {
  const SellerScope({
    super.key,
    required SellerController controller,
    required super.child,
  }) : super(notifier: controller);

  static SellerController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SellerScope>()!.notifier!;

  static SellerController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SellerScope>()!.notifier!;
}

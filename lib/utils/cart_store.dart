import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/data/product_data.dart';
import 'package:flutter_application_1/models/product.dart';

/// A product and how many of it (used in the cart and inside orders).
class CartItem {
  final Product product;
  int quantity;
  CartItem(this.product, this.quantity);
}

/// A placed order.
class Order {
  final String id;
  final DateTime date;
  final List<CartItem> items;
  final String status; // Processing, Shipped or Delivered

  Order({
    required this.id,
    required this.date,
    required this.items,
    required this.status,
  });

  double get total => items.fold(
    0.0,
    (sum, item) => sum + item.product.discountedPrice * item.quantity,
  );

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}

/// Shared cart + orders, used by the Home, Cart and Orders pages.
/// It is a ChangeNotifier: pages listen to it and rebuild automatically.
class CartStore extends ChangeNotifier {
  CartStore._() {
    _seedDemoOrders();
  }
  static final CartStore instance = CartStore._();

  final Map<int, CartItem> _cart = {};
  final List<Order> _orders = [];
  int _orderCounter = 10232;

  // ---------------- Cart ----------------
  List<CartItem> get items => _cart.values.toList();

  int get cartCount => _cart.values.fold(0, (sum, i) => sum + i.quantity);

  double get cartTotal => _cart.values.fold(
    0.0,
    (sum, i) => sum + i.product.discountedPrice * i.quantity,
  );

  double get cartOriginalTotal =>
      _cart.values.fold(0.0, (sum, i) => sum + i.product.price * i.quantity);

  void addToCart(Product product, {int qty = 1}) {
    final existing = _cart[product.id];
    if (existing != null) {
      existing.quantity += qty;
    } else {
      _cart[product.id] = CartItem(product, qty);
    }
    notifyListeners();
  }

  /// delta = +1 or -1. Going below 1 removes the item.
  void changeQuantity(Product product, int delta) {
    final item = _cart[product.id];
    if (item == null) return;
    item.quantity += delta;
    if (item.quantity <= 0) _cart.remove(product.id);
    notifyListeners();
  }

  void remove(Product product) {
    _cart.remove(product.id);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // ---------------- Orders ----------------
  List<Order> get orders => List.unmodifiable(_orders);

  /// Turns the current cart into an order (newest first) and empties the cart.
  Order placeOrder() {
    final order = Order(
      id: 'TN${_orderCounter++}',
      date: DateTime.now(),
      items: _cart.values.map((i) => CartItem(i.product, i.quantity)).toList(),
      status: 'Processing',
    );
    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return order;
  }

  void _seedDemoOrders() {
    Product byId(int id) => ProductData.products.firstWhere((p) => p.id == id);
    _orders.addAll([
      Order(
        id: 'TN10231',
        date: DateTime(2026, 11, 2),
        items: [CartItem(byId(8), 1), CartItem(byId(9), 1)],
        status: 'Delivered',
      ),
      Order(
        id: 'TN10198',
        date: DateTime(2026, 10, 21),
        items: [CartItem(byId(7), 2)],
        status: 'Delivered',
      ),
    ]);
  }
}

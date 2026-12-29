// import 'package:flutter/foundation.dart';
// import 'package:flutter_application_1/models/product.dart';
// import 'package:flutter_application_1/services/api_service.dart';

// /// A product and how many of it (used in the cart and inside orders).
// class CartItem {
//   final Product product;
//   int quantity;
//   CartItem(this.product, this.quantity);

//   /// { "quantity": 2, "product": { ... } }
//   factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
//     Product.fromJson(Map<String, dynamic>.from(j['product'] as Map)),
//     (j['quantity'] as num).toInt(),
//   );
// }

// /// A placed order.
// class Order {
//   final String id;
//   final DateTime date;
//   final List<CartItem> items;
//   final String status; // Processing, Shipped or Delivered

//   Order({
//     required this.id,
//     required this.date,
//     required this.items,
//     required this.status,
//   });

//   factory Order.fromJson(Map<String, dynamic> j) => Order(
//     id: j['id'] as String,
//     date: DateTime.parse(j['date'] as String).toLocal(),
//     status: j['status'] as String,
//     items: (j['items'] as List)
//         .map((i) => CartItem.fromJson(Map<String, dynamic>.from(i as Map)))
//         .toList(),
//   );

//   double get total => items.fold(
//     0.0,
//     (sum, item) => sum + item.product.discountedPrice * item.quantity,
//   );

//   int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
// }

// /// Shared cart + orders, used by the Home, Cart and Orders pages.
// ///
// /// The cart still updates instantly on screen (so the UI feels fast), and every
// /// change is also sent to the API in the background, one request at a time.
// /// After login / app start call [loadFromServer] to fill it from the database.
// class CartStore extends ChangeNotifier {
//   CartStore._();
//   static final CartStore instance = CartStore._();

//   final ApiService _api = ApiService.instance;
//   final Map<int, CartItem> _cart = {};
//   final List<Order> _orders = [];

//   // Background requests run one after another so the server sees them in order.
//   Future<void> _queue = Future.value();

//   /// Set when a cart change could not be saved, so the UI can say so.
//   final ValueNotifier<String?> syncError = ValueNotifier(null);

//   void _sync(Future<void> Function() job) {
//     if (!_api.isLoggedIn) return;
//     _queue = _queue.then((_) => job()).catchError((_) async {
//       syncError.value = null; // so the same message can fire again
//       syncError.value = "Couldn't save your cart change. Check your connection.";
//       await loadFromServer(); // go back to what the server has
//     });
//   }

//   // ---------------- Server sync ----------------
//   Future<void> loadFromServer() async {
//     if (!_api.isLoggedIn) return;
//     try {
//       final cart = await _api.getCart();
//       final orders = await _api.getOrders();
//       _cart.clear();
//       for (final i in (cart['items'] as List)) {
//         final item = CartItem.fromJson(Map<String, dynamic>.from(i as Map));
//         _cart[item.product.id] = item;
//       }
//       _orders
//         ..clear()
//         ..addAll(
//           orders.map(
//             (o) => Order.fromJson(Map<String, dynamic>.from(o as Map)),
//           ),
//         );
//       notifyListeners();
//     } catch (_) {
//       // Offline or token expired: keep whatever is on screen.
//     }
//   }

//   /// Call on logout so the next user does not see this user's data.
//   void reset() {
//     _cart.clear();
//     _orders.clear();
//     _queue = Future.value();
//     notifyListeners();
//   }

//   // ---------------- Cart ----------------
//   List<CartItem> get items => _cart.values.toList();

//   int get cartCount => _cart.values.fold(0, (sum, i) => sum + i.quantity);

//   double get cartTotal => _cart.values.fold(
//     0.0,
//     (sum, i) => sum + i.product.discountedPrice * i.quantity,
//   );

//   double get cartOriginalTotal =>
//       _cart.values.fold(0.0, (sum, i) => sum + i.product.price * i.quantity);

//   void addToCart(Product product, {int qty = 1}) {
//     final existing = _cart[product.id];
//     if (existing != null) {
//       existing.quantity += qty;
//     } else {
//       _cart[product.id] = CartItem(product, qty);
//     }
//     notifyListeners();
//     _sync(() => _api.addToCart(product.id, qty));
//   }

//   /// delta = +1 or -1. Going below 1 removes the item.
//   void changeQuantity(Product product, int delta) {
//     final item = _cart[product.id];
//     if (item == null) return;
//     item.quantity += delta;
//     final newQty = item.quantity;
//     if (newQty <= 0) _cart.remove(product.id);
//     notifyListeners();
//     _sync(() => _api.setCartQuantity(product.id, newQty < 0 ? 0 : newQty));
//   }

//   void remove(Product product) {
//     _cart.remove(product.id);
//     notifyListeners();
//     _sync(() => _api.removeFromCart(product.id));
//   }

//   void clearCart() {
//     _cart.clear();
//     notifyListeners();
//     _sync(() => _api.clearCart());
//   }

//   // ---------------- Orders ----------------
//   List<Order> get orders => List.unmodifiable(_orders);

//   /// Turns the cart into an order on the server (newest first) and empties the cart.
//   /// Throws [ApiException] if it fails (show e.message to the user).
//   Future<Order> placeOrder() async {
//     await _queue; // make sure the server cart is up to date first
//     final data = await _api.placeOrder();
//     final order = Order.fromJson(Map<String, dynamic>.from(data));
//     _orders.insert(0, order);
//     _cart.clear();
//     notifyListeners();
//     return order;
//   }
// }
// import 'package:flutter/foundation.dart';
// import 'package:flutter_application_1/data/product_data.dart';
// import 'package:flutter_application_1/models/product.dart';

// /// A product and how many of it (used in the cart and inside orders).
// class CartItem {
//   final Product product;
//   int quantity;
//   CartItem(this.product, this.quantity);
// }

// /// A placed order.
// class Order {
//   final String id;
//   final DateTime date;
//   final List<CartItem> items;
//   final String status; // Processing, Shipped or Delivered

//   Order({
//     required this.id,
//     required this.date,
//     required this.items,
//     required this.status,
//   });

//   double get total => items.fold(
//     0.0,
//     (sum, item) => sum + item.product.discountedPrice * item.quantity,
//   );

//   int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
// }

// /// Shared cart + orders, used by the Home, Cart and Orders pages.
// /// It is a ChangeNotifier: pages listen to it and rebuild automatically.
// class CartStore extends ChangeNotifier {
//   CartStore._() {
//     _seedDemoOrders();
//   }
//   static final CartStore instance = CartStore._();

//   final Map<int, CartItem> _cart = {};
//   final List<Order> _orders = [];
//   int _orderCounter = 10232;

//   // ---------------- Cart ----------------
//   List<CartItem> get items => _cart.values.toList();

//   int get cartCount => _cart.values.fold(0, (sum, i) => sum + i.quantity);

//   double get cartTotal => _cart.values.fold(
//     0.0,
//     (sum, i) => sum + i.product.discountedPrice * i.quantity,
//   );

//   double get cartOriginalTotal =>
//       _cart.values.fold(0.0, (sum, i) => sum + i.product.price * i.quantity);

//   void addToCart(Product product, {int qty = 1}) {
//     final existing = _cart[product.id];
//     if (existing != null) {
//       existing.quantity += qty;
//     } else {
//       _cart[product.id] = CartItem(product, qty);
//     }
//     notifyListeners();
//   }

//   /// delta = +1 or -1. Going below 1 removes the item.
//   void changeQuantity(Product product, int delta) {
//     final item = _cart[product.id];
//     if (item == null) return;
//     item.quantity += delta;
//     if (item.quantity <= 0) _cart.remove(product.id);
//     notifyListeners();
//   }

//   void remove(Product product) {
//     _cart.remove(product.id);
//     notifyListeners();
//   }

//   void clearCart() {
//     _cart.clear();
//     notifyListeners();
//   }

//   // ---------------- Orders ----------------
//   List<Order> get orders => List.unmodifiable(_orders);

//   /// Turns the current cart into an order (newest first) and empties the cart.
//   Order placeOrder() {
//     final order = Order(
//       id: 'TN${_orderCounter++}',
//       date: DateTime.now(),
//       items: _cart.values.map((i) => CartItem(i.product, i.quantity)).toList(),
//       status: 'Processing',
//     );
//     _orders.insert(0, order);
//     _cart.clear();
//     notifyListeners();
//     return order;
//   }

//   void _seedDemoOrders() {
//     Product byId(int id) => ProductData.products.firstWhere((p) => p.id == id);
//     _orders.addAll([
//       Order(
//         id: 'TN10231',
//         date: DateTime(2026, 11, 2),
//         items: [CartItem(byId(8), 1), CartItem(byId(9), 1)],
//         status: 'Delivered',
//       ),
//       Order(
//         id: 'TN10198',
//         date: DateTime(2026, 10, 21),
//         items: [CartItem(byId(7), 2)],
//         status: 'Delivered',
//       ),
//     ]);
//   }
// }
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/notification_store.dart';

/// A product and how many of it (used in the cart and inside orders).
class CartItem {
  final Product product;
  int quantity;
  CartItem(this.product, this.quantity);

  /// { "quantity": 2, "product": { ... } }
  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
    Product.fromJson(Map<String, dynamic>.from(j['product'] as Map)),
    (j['quantity'] as num).toInt(),
  );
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

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String).toLocal(),
    status: j['status'] as String,
    items: (j['items'] as List)
        .map((i) => CartItem.fromJson(Map<String, dynamic>.from(i as Map)))
        .toList(),
  );

  double get total => items.fold(
    0.0,
    (sum, item) => sum + item.product.discountedPrice * item.quantity,
  );

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}

/// Shared cart + orders, used by the Home, Cart and Orders pages.
///
/// The cart still updates instantly on screen (so the UI feels fast), and every
/// change is also sent to the API in the background, one request at a time.
/// After login / app start call [loadFromServer] to fill it from the database.
class CartStore extends ChangeNotifier {
  CartStore._();
  static final CartStore instance = CartStore._();

  final ApiService _api = ApiService.instance;
  final Map<int, CartItem> _cart = {};
  final List<Order> _orders = [];

  // Background requests run one after another so the server sees them in order.
  Future<void> _queue = Future.value();

  /// Set when a cart change could not be saved, so the UI can say so.
  final ValueNotifier<String?> syncError = ValueNotifier(null);

  void _sync(Future<void> Function() job) {
    if (!_api.isLoggedIn) return;
    _queue = _queue.then((_) => job()).catchError((err) async {
      syncError.value = null; // so the same message can fire again
      syncError.value = err is ApiException
          ? err.message
          : "Couldn't save your cart change. Check your connection.";
      await loadFromServer(); // go back to what the server has
    });
  }

  // ---------------- Server sync ----------------
  Future<void> loadFromServer() async {
    if (!_api.isLoggedIn) return;
    try {
      final cart = await _api.getCart();
      final orders = await _api.getOrders();
      _cart.clear();
      for (final i in (cart['items'] as List)) {
        final item = CartItem.fromJson(Map<String, dynamic>.from(i as Map));
        _cart[item.product.id] = item;
      }
      _orders
        ..clear()
        ..addAll(
          orders.map(
            (o) => Order.fromJson(Map<String, dynamic>.from(o as Map)),
          ),
        );
      notifyListeners();
    } catch (_) {
      // Offline or token expired: keep whatever is on screen.
    }
  }

  /// Call on logout so the next user does not see this user's data.
  void reset() {
    _cart.clear();
    _orders.clear();
    _queue = Future.value();
    notifyListeners();
  }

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
    _sync(() => _api.addToCart(product.id, qty, product: product));
  }

  /// delta = +1 or -1. Going below 1 removes the item.
  void changeQuantity(Product product, int delta) {
    final item = _cart[product.id];
    if (item == null) return;
    item.quantity += delta;
    final newQty = item.quantity;
    if (newQty <= 0) _cart.remove(product.id);
    notifyListeners();
    _sync(
      () => _api.setCartQuantity(
        product.id,
        newQty < 0 ? 0 : newQty,
        product: product,
      ),
    );
  }

  void remove(Product product) {
    _cart.remove(product.id);
    notifyListeners();
    _sync(() => _api.removeFromCart(product.id));
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
    _sync(() => _api.clearCart());
  }

  // ---------------- Orders ----------------
  List<Order> get orders => List.unmodifiable(_orders);

  /// Turns the cart into an order on the server (newest first) and empties the cart.
  /// Throws [ApiException] if it fails (show e.message to the user).
  /// Waits until all cart changes are saved on the server.
  Future<void> flush() => _queue;

  Future<Order> placeOrder(Map<String, dynamic> payment) async {
    await _queue; // make sure the server cart is up to date first
    final data = await _api.placeOrder(payment);
    final order = Order.fromJson(Map<String, dynamic>.from(data));
    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    NotificationStore.instance.loadFromServer(silent: true);
    return order;
  }
}

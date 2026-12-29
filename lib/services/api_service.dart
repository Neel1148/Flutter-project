import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/utils/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown for every API problem (wrong password, no internet, server error...).
/// [message] is safe to show to the user.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Talks to the CodeIgniter API. It returns plain JSON (Map / List);
/// the models (Product.fromJson, Order.fromJson...) turn that into objects.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const _tokenKey = 'technova_token';
  static const _userKey = 'technova_user';
  static const _originKey = 'technova_api_origin';
  String? _token;
  Future<bool>? _refreshingTunnel;

  /// The logged-in user (id, name, email, phone, address, photo).
  /// Widgets can listen to it (e.g. the drawer) so they update after a profile edit.
  final ValueNotifier<Map<String, dynamic>?> userNotifier = ValueNotifier(null);
  Map<String, dynamic>? get user => userNotifier.value;

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  /// Call once in main() so a saved login and latest tunnel URL survive restarts.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    ApiConfig.setLiveOrigin(prefs.getString(_originKey));
    _token = prefs.getString(_tokenKey);
    final saved = prefs.getString(_userKey);
    if (_token != null && saved != null) {
      try {
        userNotifier.value = Map<String, dynamic>.from(
          jsonDecode(saved) as Map,
        );
      } catch (_) {}
    }
    // Pull the latest auto-generated tunnel URL in the background.
    unawaited(refreshServerOrigin());
  }

  Future<void> _setUser(Map<String, dynamic>? u) async {
    userNotifier.value = u;
    final prefs = await SharedPreferences.getInstance();
    if (u == null) {
      await prefs.remove(_userKey);
    } else {
      await prefs.setString(_userKey, jsonEncode(u));
    }
  }

  Future<void> _setToken(String? token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_tokenKey);
      await _setUser(null);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  /// Fetches the latest active tunnel URL published by the PC launcher.
  /// Returns true if the URL changed or was refreshed successfully.
  Future<bool> refreshServerOrigin() {
    final pending = _refreshingTunnel;
    if (pending != null) return pending;

    final future = _fetchAndSaveOrigin().whenComplete(() {
      _refreshingTunnel = null;
    });
    _refreshingTunnel = future;
    return future;
  }

  Future<bool> _fetchAndSaveOrigin() async {
    // On Android Emulator, 10.0.2.2 reaches the host PC directly without
    // routing through the Pinggy tunnel. Probe it in parallel with remote
    // discovery so physical devices on other networks incur zero extra delay.
    final emulatorFuture =
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? () async {
            final localOrigin = 'http://10.0.2.2:${ApiConfig.port}';
            try {
              final res = await http
                  .get(Uri.parse('$localOrigin/api/categories'))
                  .timeout(const Duration(milliseconds: 800));
              if (res.statusCode == 200) return localOrigin;
            } catch (_) {}
            return null;
          }()
        : Future<String?>.value(null);

    final url = ApiConfig.discoveryUrl;
    Future<String?> remoteFuture() async {
      if (url.isEmpty) return null;
      try {
        final uri = Uri.parse(url).replace(
          queryParameters: {
            't': DateTime.now().millisecondsSinceEpoch.toString(),
          },
        );
        final res = await http
            .get(
              uri,
              headers: {
                'Accept': 'application/json',
                'Cache-Control': 'no-cache',
              },
            )
            .timeout(const Duration(seconds: 6));
        if (res.statusCode != 200) return null;
        final decoded = jsonDecode(res.body);
        if (decoded is! Map) return null;
        final next = ApiConfig.normalizeOrigin(decoded['tunnelUrl'] as String?);
        return next.isEmpty ? null : next;
      } catch (_) {
        return null;
      }
    }

    final localOrigin = await emulatorFuture;
    if (localOrigin != null) {
      final changed = ApiConfig.liveOrigin != localOrigin;
      ApiConfig.setLiveOrigin(localOrigin);
      return changed;
    }

    final next = await remoteFuture();
    if (next == null) return false;

    final changed = ApiConfig.liveOrigin != next;
    ApiConfig.setLiveOrigin(next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_originKey, next);
    return changed;
  }

  // ---------------- core request ----------------
  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool auth = true,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    Future<http.Response> execute() {
      var uri = Uri.parse('${ApiConfig.baseUrl}$path');
      if (query != null && query.isNotEmpty) {
        uri = uri.replace(queryParameters: query);
      }
      final headers = <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (auth && _token != null) 'Authorization': 'Bearer $_token',
      };
      final encoded = body == null ? null : jsonEncode(body);
      return switch (method) {
        'POST' => http.post(uri, headers: headers, body: encoded),
        'PUT' => http.put(uri, headers: headers, body: encoded),
        'DELETE' => http.delete(uri, headers: headers),
        _ => http.get(uri, headers: headers),
      };
    }

    // If initial discovery is still in flight (or we haven't fetched a live
    // origin yet), resolve it before sending so we don't wait on a stale fallback.
    if (ApiConfig.apiOrigin.trim().isEmpty &&
        ApiConfig.discoveryUrl.isNotEmpty &&
        (ApiConfig.liveOrigin == null || _refreshingTunnel != null)) {
      await refreshServerOrigin();
    }

    bool isDeadTunnelResponse(http.Response r) {
      if (r.statusCode != 404 && r.statusCode < 500) {
        return false;
      }
      try {
        final decoded = jsonDecode(r.body);
        return decoded is! Map;
      } catch (_) {
        // Pinggy returns an HTML error page when a tunnel is dead/expired.
        return true;
      }
    }

    http.Response res;
    try {
      res = await execute().timeout(timeout);
      if (isDeadTunnelResponse(res)) {
        final updated = await refreshServerOrigin();
        if (updated) {
          res = await execute().timeout(timeout);
        }
      }
    } catch (firstErr) {
      // If the tunnel expired, pull the newest URL from Firebase Hosting and retry once.
      final updated = await refreshServerOrigin();
      if (updated) {
        try {
          res = await execute().timeout(timeout);
        } on TimeoutException {
          throw ApiException('The server is taking too long to respond.');
        } catch (_) {
          throw ApiException('Cannot reach the server. Is the API running?');
        }
      } else if (firstErr is TimeoutException) {
        throw ApiException('The server is taking too long to respond.');
      } else {
        throw ApiException('Cannot reach the server. Is the API running?');
      }
    }

    var json = <String, dynamic>{};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {}
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return json['data'];

    // Token expired or deleted -> forget it, user must login again.
    if (res.statusCode == 401 && auth) await _setToken(null);

    var message =
        (json['message'] as String?) ??
        'Something went wrong (${res.statusCode})';
    final errors = json['errors'];
    if (errors is Map && errors.isNotEmpty) {
      message = errors.values.first.toString();
    }
    throw ApiException(message, statusCode: res.statusCode);
  }

  Map<String, dynamic> _map(dynamic d) => Map<String, dynamic>.from(d as Map);
  List<dynamic> _list(dynamic d) => List<dynamic>.from(d as List);

  // ---------------- auth ----------------
  Future<Map<String, dynamic>> _saveSession(dynamic data) async {
    final m = _map(data);
    await _setToken(m['token'] as String);
    final u = _map(m['user']);
    await _setUser(u);
    return u; // the logged-in user
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final data = await _send(
      'POST',
      '/auth/register',
      auth: false,
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );
    return _saveSession(data);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await _send(
      'POST',
      '/auth/login',
      auth: false,
      body: {'email': email, 'password': password},
    );
    return _saveSession(data);
  }

  /// [idToken] = FirebaseAuth.instance.currentUser.getIdToken()
  Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final data = await _send(
      'POST',
      '/auth/google',
      auth: false,
      body: {'id_token': idToken},
    );
    return _saveSession(data);
  }

  Future<void> logout() async {
    try {
      if (isLoggedIn) await _send('POST', '/auth/logout');
    } catch (_) {}
    await _setToken(null);
  }

  Future<void> forgotPassword(String email) => _send(
    'POST',
    '/auth/forgot-password',
    auth: false,
    body: {'email': email},
  );

  Future<void> resetPassword(String email, String code, String password) =>
      _send(
        'POST',
        '/auth/reset-password',
        auth: false,
        body: {'email': email, 'code': code, 'password': password},
      );

  // ---------------- profile ----------------
  Future<Map<String, dynamic>> getProfile() async {
    final p = _map(await _send('GET', '/profile'));
    await _setUser({
      'id': p['id'],
      'name': p['name'],
      'email': p['email'],
      'phone': p['phone'],
      'address': p['address'],
      'photo': p['photo'],
    });
    return p;
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? address,
  }) async {
    final data = await _send(
      'PUT',
      '/profile',
      body: {'name': name, 'email': email, 'phone': phone, 'address': ?address},
    );
    final u = _map(data);
    await _setUser(u);
    return u;
  }

  Future<Map<String, dynamic>> uploadProfilePhoto(
    Uint8List bytes,
    String filename,
  ) async {
    if (ApiConfig.apiOrigin.trim().isEmpty &&
        ApiConfig.discoveryUrl.isNotEmpty &&
        (ApiConfig.liveOrigin == null || _refreshingTunnel != null)) {
      await refreshServerOrigin();
    }

    Future<http.Response> sendMultipart() async {
      final uri = Uri.parse('${ApiConfig.baseUrl}/profile/photo');
      final req = http.MultipartRequest('POST', uri)
        ..headers['Accept'] = 'application/json';
      if (_token != null) {
        req.headers['Authorization'] = 'Bearer $_token';
      }
      req.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          bytes,
          filename: filename.isEmpty ? 'avatar.jpg' : filename,
        ),
      );
      final streamed = await req.send().timeout(const Duration(seconds: 25));
      return http.Response.fromStream(streamed);
    }

    http.Response res;
    try {
      res = await sendMultipart();
    } catch (firstErr) {
      final updated = await refreshServerOrigin();
      if (updated) {
        try {
          res = await sendMultipart();
        } on TimeoutException {
          throw ApiException('The server is taking too long to respond.');
        } catch (_) {
          throw ApiException('Cannot reach the server. Is the API running?');
        }
      } else if (firstErr is TimeoutException) {
        throw ApiException('The server is taking too long to respond.');
      } else {
        throw ApiException('Cannot reach the server. Is the API running?');
      }
    }

    var json = <String, dynamic>{};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {}
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final u = _map(json['data']);
      await _setUser(u);
      return u;
    }

    if (res.statusCode == 401) await _setToken(null);
    throw ApiException(
      (json['message'] as String?) ?? 'Upload failed (${res.statusCode})',
      statusCode: res.statusCode,
    );
  }

  Future<Map<String, dynamic>> removeProfilePhoto() async {
    final u = _map(await _send('DELETE', '/profile/photo'));
    await _setUser(u);
    return u;
  }

  // ---------------- catalog (public) ----------------
  static const List<String> dummyJsonProductUrls = [
    'https://dummyjson.com/products/category/smartphones',
    'https://dummyjson.com/products/category/laptops',
    'https://dummyjson.com/products/search?q=earbuds',
    'https://dummyjson.com/products/search?q=headphones',
    'https://dummyjson.com/products/category/tablets',
    'https://dummyjson.com/products/search?q=watch',
    'https://dummyjson.com/products/search?q=smartwatch',
    'https://dummyjson.com/products/search?q=keyboard',
  ];

  Future<List<Product>> fetchDummyJsonProducts() async {
    final responses = await Future.wait(
      dummyJsonProductUrls.map(
        (url) => http.get(Uri.parse(url)).timeout(const Duration(seconds: 15)),
      ),
    );

    final products = <Product>[];
    final seenIds = <int>{};
    for (final res in responses) {
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw ApiException(
          'Failed to load products (${res.statusCode})',
          statusCode: res.statusCode,
        );
      }
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (decoded['products'] as List?) ?? const [];
      for (final item in list) {
        final product = Product.fromDummyJson(
          Map<String, dynamic>.from(item as Map),
        );
        if (seenIds.add(product.id)) {
          products.add(product);
        }
      }
    }
    return products;
  }

  Future<List<dynamic>> getCategories() async =>
      _list(await _send('GET', '/categories', auth: false));

  Future<List<dynamic>> getProducts({String? category, String? query}) async =>
      _list(
        await _send(
          'GET',
          '/products',
          auth: false,
          query: {
            'category': ?category,
            if (query != null && query.isNotEmpty) 'q': query,
          },
        ),
      );

  // ---------------- cart ----------------
  Future<Map<String, dynamic>> getCart() async =>
      _map(await _send('GET', '/cart'));

  Future<void> addToCart(int productId, int quantity, {Product? product}) =>
      _send(
        'POST',
        '/cart',
        body: {
          'product_id': productId,
          'quantity': quantity,
          if (product != null) 'product': product.toApiJson(),
        },
      );

  /// Sets the exact quantity (0 removes the item).
  Future<void> setCartQuantity(
    int productId,
    int quantity, {
    Product? product,
  }) => _send(
    'PUT',
    '/cart/$productId',
    body: {
      'quantity': quantity,
      if (product != null) 'product': product.toApiJson(),
    },
  );

  Future<void> removeFromCart(int productId) =>
      _send('DELETE', '/cart/$productId');

  Future<void> clearCart() => _send('DELETE', '/cart');

  // ---------------- orders ----------------
  Future<Map<String, dynamic>> createPayment() async => _map(
    await _send(
      'POST',
      '/payments/create',
      timeout: const Duration(seconds: 30),
    ),
  );

  Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> payment) async =>
      _map(
        await _send(
          'POST',
          '/orders',
          body: payment,
          timeout: const Duration(seconds: 30),
        ),
      );

  Future<List<dynamic>> getOrders() async =>
      _list(await _send('GET', '/orders'));

  // ---------------- wishlist ----------------
  Future<List<int>> getWishlistIds() async {
    final data = _map(await _send('GET', '/wishlist'));
    return (data['ids'] as List).map((e) => (e as num).toInt()).toList();
  }

  /// Returns true if the product is now in the wishlist.
  Future<bool> toggleWishlist(int productId, {Product? product}) async {
    final data = _map(
      await _send(
        'POST',
        '/wishlist/$productId',
        body: product != null ? {'product': product.toApiJson()} : null,
      ),
    );
    return data['wishlisted'] == true;
  }

  // ---------------- notifications ----------------
  Future<Map<String, dynamic>> getNotifications({String? category}) async =>
      _map(
        await _send(
          'GET',
          '/notifications',
          query: {
            if (category != null && category.isNotEmpty) 'category': category,
          },
        ),
      );

  Future<void> markNotificationRead(int id) =>
      _send('POST', '/notifications/$id/read');

  Future<void> markAllNotificationsRead() =>
      _send('POST', '/notifications/read-all');

  Future<void> deleteNotification(int id) =>
      _send('DELETE', '/notifications/$id');
}

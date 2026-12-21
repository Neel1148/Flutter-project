import 'package:flutter/material.dart';

/// A selectable color for a product (name + the color shown in the circle).
class ProductColor {
  final String name;
  final Color color;
  const ProductColor(this.name, this.color);

  factory ProductColor.fromJson(Map<String, dynamic> j) => ProductColor(
    (j['name'] as String?) ?? '',
    _parseHexColor((j['hex'] as String?) ?? '#2563EB'),
  );
}

Color _parseHexColor(String hex) {
  final cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) {
    return Color(int.parse('FF$cleaned', radix: 16));
  }
  if (cleaned.length == 8) {
    return Color(int.parse(cleaned, radix: 16));
  }
  return const Color(0xFF2563EB);
}

/// A product category such as "Laptops".
class ProductCategory {
  final String name;
  final IconData icon;
  final Color color;
  const ProductCategory(this.name, this.icon, this.color);
}

/// One electronic product. `price` is the original price (MRP).
class Product {
  final int id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final int discountPercent;
  final double rating;
  final int reviews;
  final String imageUrl;
  final String description;
  final List<ProductColor> colors;
  final bool isFeatured;
  final bool isBestSeller;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.discountPercent,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.description,
    required this.colors,
    this.isFeatured = false,
    this.isBestSeller = false,
  });

  bool get hasDiscount => discountPercent > 0;

  /// Price after discount, rounded to a whole rupee.
  double get discountedPrice =>
      (price * (100 - discountPercent) / 100).roundToDouble();

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: (j['id'] as num).toInt(),
    name: (j['name'] as String?) ?? '',
    brand: (j['brand'] as String?) ?? '',
    category: (j['category'] as String?) ?? '',
    price: (j['price'] as num).toDouble(),
    discountPercent: ((j['discount_percent'] as num?) ?? 0).toInt(),
    rating: ((j['rating'] as num?) ?? 0).toDouble(),
    reviews: ((j['reviews'] as num?) ?? 0).toInt(),
    imageUrl: (j['image_url'] as String?) ?? '',
    description: (j['description'] as String?) ?? '',
    colors: (j['colors'] as List? ?? const [])
        .map((c) => ProductColor.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList(),
    isFeatured: j['is_featured'] == true || j['is_featured'] == 1,
    isBestSeller: j['is_best_seller'] == true || j['is_best_seller'] == 1,
  );
}

/// Formats a number like 119999 as "₹1,19,999" (Indian grouping).
String formatPrice(double amount) {
  final digits = amount.round().toString();
  if (digits.length <= 3) return '₹$digits';

  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '₹${groups.join(',')},$lastThree';
}

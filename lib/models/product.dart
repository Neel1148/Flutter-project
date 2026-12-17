import 'package:flutter/material.dart';

/// A selectable color for a product (name + the color shown in the circle).
class ProductColor {
  final String name;
  final Color color;
  const ProductColor(this.name, this.color);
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

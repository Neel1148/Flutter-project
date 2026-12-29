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
  final double? salePriceOverride;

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
    this.salePriceOverride,
  });

  bool get hasDiscount => discountPercent > 0;

  /// Price after discount, rounded to a whole rupee.
  double get discountedPrice =>
      salePriceOverride ?? (price * (100 - discountPercent) / 100).roundToDouble();

  Map<String, dynamic> toApiJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'category': category,
    'price': price,
    'discount_percent': discountPercent,
    'rating': rating,
    'reviews': reviews,
    'image_url': imageUrl,
    'description': description,
    'is_featured': isFeatured,
    'is_best_seller': isBestSeller,
  };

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

  /// Parses a product item from https://dummyjson.com/products
  factory Product.fromDummyJson(Map<String, dynamic> j) {
    final rawCategory = ((j['category'] as String?) ?? 'General').trim();
    final formattedCategory = rawCategory
        .split(RegExp(r'[-_\s]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    final images = j['images'] as List?;
    final thumb = (j['thumbnail'] as String?)?.trim() ?? '';
    final imageUrl = thumb.isNotEmpty
        ? thumb
        : (images != null && images.isNotEmpty ? '${images.first}' : '');

    final usdPrice = ((j['price'] as num?) ?? 0).toDouble();
    final inrPrice = (usdPrice * 85).roundToDouble();
    final discount = ((j['discountPercentage'] as num?) ?? 0).round().clamp(
      0,
      90,
    );
    final rating = ((j['rating'] as num?) ?? 0).toDouble();
    final reviewsList = j['reviews'] as List?;

    final rawId = (j['id'] as num).toInt();

    return Product(
      id: 10000 + rawId,
      name: (j['title'] as String?) ?? 'Product',
      brand: ((j['brand'] as String?) ?? '').trim().isNotEmpty
          ? (j['brand'] as String).trim()
          : formattedCategory,
      category: formattedCategory,
      price: inrPrice,
      discountPercent: discount,
      rating: double.parse(rating.toStringAsFixed(1)),
      reviews: reviewsList?.length ?? 0,
      imageUrl: imageUrl,
      description: (j['description'] as String?) ?? '',
      colors: const [
        ProductColor('Classic', Color(0xFF1F2937)),
        ProductColor('Silver', Color(0xFFD1D5DB)),
        ProductColor('Ocean Blue', Color(0xFF2563EB)),
      ],
      isFeatured: rating >= 4.0 || discount >= 15,
      isBestSeller: rating >= 4.2,
    );
  }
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

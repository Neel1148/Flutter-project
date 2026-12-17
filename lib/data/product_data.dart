import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/product.dart';

/// Sample catalog categories and electronics products for TechNova.
class ProductData {
  static const List<ProductCategory> categories = [
    ProductCategory('Phones', Icons.smartphone, Color(0xFF2563EB)),
    ProductCategory('Laptops', Icons.laptop_mac, Color(0xFF7C5CFF)),
    ProductCategory('Audio', Icons.headphones, Color(0xFF0EA5E9)),
    ProductCategory('Watches', Icons.watch, Color(0xFF10B981)),
    ProductCategory('Gaming', Icons.sports_esports, Color(0xFFF59E0B)),
    ProductCategory('Accessories', Icons.cable, Color(0xFFEC4899)),
  ];

  static const List<Product> products = [
    Product(
      id: 1,
      name: 'iPhone 16 Pro',
      brand: 'Apple',
      category: 'Phones',
      price: 119900,
      discountPercent: 8,
      rating: 4.8,
      reviews: 1240,
      imageUrl:
          'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=600',
      description:
          'Aerospace-grade titanium design, A18 Pro chip, 48MP Fusion camera system, and all-day battery life.',
      colors: [
        ProductColor('Desert Titanium', Color(0xFFC5A880)),
        ProductColor('Black Titanium', Color(0xFF1F2937)),
        ProductColor('Natural Titanium', Color(0xFF9CA3AF)),
      ],
      isFeatured: true,
      isBestSeller: true,
    ),
    Product(
      id: 2,
      name: 'Galaxy S25 Ultra',
      brand: 'Samsung',
      category: 'Phones',
      price: 129999,
      discountPercent: 12,
      rating: 4.7,
      reviews: 980,
      imageUrl:
          'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=600',
      description:
          'Pro-grade 200MP camera, integrated S Pen, Dynamic AMOLED 2X display, and Galaxy AI tools.',
      colors: [
        ProductColor('Titanium Gray', Color(0xFF6B7280)),
        ProductColor('Titanium Blue', Color(0xFF2563EB)),
        ProductColor('Titanium Black', Color(0xFF111827)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 3,
      name: 'MacBook Air M3',
      brand: 'Apple',
      category: 'Laptops',
      price: 114900,
      discountPercent: 10,
      rating: 4.9,
      reviews: 865,
      imageUrl:
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600',
      description:
          'Supercharged by the M3 chip with a 13.6-inch Liquid Retina display, fanless silent design, and up to 18 hours of battery.',
      colors: [
        ProductColor('Midnight', Color(0xFF1E293B)),
        ProductColor('Starlight', Color(0xFFE5DFD3)),
        ProductColor('Space Gray', Color(0xFF64748B)),
      ],
      isFeatured: true,
      isBestSeller: true,
    ),
    Product(
      id: 4,
      name: 'ROG Zephyrus G16',
      brand: 'ASUS',
      category: 'Laptops',
      price: 169990,
      discountPercent: 15,
      rating: 4.7,
      reviews: 410,
      imageUrl:
          'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=600',
      description:
          'Ultra-slim OLED gaming laptop powered by RTX graphics, high-refresh display, and precision CNC aluminum chassis.',
      colors: [
        ProductColor('Eclipse Gray', Color(0xFF374151)),
        ProductColor('Platinum White', Color(0xFFE5E7EB)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 5,
      name: 'WH-1000XM5 ANC',
      brand: 'Sony',
      category: 'Audio',
      price: 34990,
      discountPercent: 25,
      rating: 4.8,
      reviews: 2150,
      imageUrl:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600',
      description:
          'Industry-leading noise cancellation with 8 microphones, crystal-clear hands-free calling, and 30-hour battery.',
      colors: [
        ProductColor('Matte Black', Color(0xFF111827)),
        ProductColor('Silver', Color(0xFFD1D5DB)),
        ProductColor('Midnight Blue', Color(0xFF1E3A8A)),
      ],
      isFeatured: true,
      isBestSeller: true,
    ),
    Product(
      id: 6,
      name: 'AirPods Pro 2',
      brand: 'Apple',
      category: 'Audio',
      price: 24900,
      discountPercent: 16,
      rating: 4.8,
      reviews: 3120,
      imageUrl:
          'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=600',
      description:
          'H2 chip audio processing, Adaptive Transparency, Personalized Spatial Audio, and MagSafe USB-C charging case.',
      colors: [
        ProductColor('White', Color(0xFFF9FAFB)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 7,
      name: 'Watch Series 10',
      brand: 'Apple',
      category: 'Watches',
      price: 46900,
      discountPercent: 10,
      rating: 4.6,
      reviews: 640,
      imageUrl:
          'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=600',
      description:
          'Thinnest Apple Watch ever with a wide-angle OLED display, sleep & workout tracking, and fast charging.',
      colors: [
        ProductColor('Jet Black', Color(0xFF0F172A)),
        ProductColor('Rose Gold', Color(0xFFE0AFA0)),
        ProductColor('Silver', Color(0xFFD1D5DB)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 8,
      name: 'DualSense Wireless',
      brand: 'Sony',
      category: 'Gaming',
      price: 6390,
      discountPercent: 20,
      rating: 4.7,
      reviews: 1580,
      imageUrl:
          'https://images.unsplash.com/photo-1606144042614-b2417e99c4e3?w=600',
      description:
          'Immersive haptic feedback, adaptive triggers, built-in microphone, and ergonomic two-tone design.',
      colors: [
        ProductColor('Cosmic White', Color(0xFFF3F4F6)),
        ProductColor('Midnight Black', Color(0xFF1F2937)),
        ProductColor('Cobalt Blue', Color(0xFF2563EB)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 9,
      name: 'Keychron K2 Pro',
      brand: 'Keychron',
      category: 'Gaming',
      price: 9499,
      discountPercent: 30,
      rating: 4.7,
      reviews: 530,
      imageUrl:
          'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600',
      description:
          '75% wireless mechanical keyboard with QMK/VIA support, hot-swappable switches, and PBT keycaps.',
      colors: [
        ProductColor('Carbon Black', Color(0xFF1F2937)),
        ProductColor('Retro Gray', Color(0xFF9CA3AF)),
      ],
    ),
    Product(
      id: 10,
      name: '65W GaN Fast Charger',
      brand: 'Anker',
      category: 'Accessories',
      price: 3999,
      discountPercent: 40,
      rating: 4.6,
      reviews: 890,
      imageUrl:
          'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=600',
      description:
          'Compact 3-port USB-C GaN charger capable of fast-charging laptops, tablets, and phones simultaneously.',
      colors: [
        ProductColor('Graphite', Color(0xFF374151)),
        ProductColor('Frost White', Color(0xFFF9FAFB)),
      ],
    ),
  ];

  static List<Product> get featured =>
      products.where((p) => p.isFeatured).toList();

  static List<Product> get specialOffers =>
      products.where((p) => p.hasDiscount).toList();

  static List<Product> get bestSellers =>
      products.where((p) => p.isBestSeller).toList();

  static List<Product> byCategory(String category) =>
      products.where((p) => p.category == category).toList();
}

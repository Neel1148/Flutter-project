import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/product.dart';

/// Sample catalog categories and products for TechNova (with live DummyJSON override).
class ProductData {
  static List<Product>? _remoteProducts;
  static List<ProductCategory>? _remoteCategories;

  static List<ProductCategory> get categories =>
      _remoteCategories ?? _defaultCategories;

  static List<Product> get products => _remoteProducts ?? _defaultProducts;

  static void setProducts(List<Product> items) {
    if (items.isEmpty) return;
    _remoteProducts = List.unmodifiable(items);
    final seen = <String>{};
    final cats = <ProductCategory>[];
    for (final p in items) {
      if (seen.add(p.category)) {
        final style = _categoryStyle(p.category);
        cats.add(ProductCategory(p.category, style.$1, style.$2));
      }
    }
    _remoteCategories = List.unmodifiable(cats);
  }

  static (IconData, Color) _categoryStyle(String category) {
    switch (category.toLowerCase()) {
      case 'beauty':
        return (Icons.face_retouching_natural, const Color(0xFFEC4899));
      case 'fragrances':
        return (Icons.spa_outlined, const Color(0xFF8B5CF6));
      case 'furniture':
        return (Icons.chair_outlined, const Color(0xFFF59E0B));
      case 'groceries':
        return (Icons.local_grocery_store_outlined, const Color(0xFF10B981));
      case 'smartphones':
      case 'phones':
        return (Icons.smartphone, const Color(0xFF2563EB));
      case 'laptops':
        return (Icons.laptop_mac, const Color(0xFF7C5CFF));
      case 'tablets':
        return (Icons.tablet_mac, const Color(0xFF0EA5E9));
      case 'mobile accessories':
      case 'accessories':
        return (Icons.headphones, const Color(0xFFEC4899));
      case 'mens watches':
      case 'womens watches':
      case 'watches':
        return (Icons.watch, const Color(0xFF10B981));
      default:
        return (Icons.category_outlined, const Color(0xFF0EA5E9));
    }
  }

  static const List<ProductCategory> _defaultCategories = [
    ProductCategory('Smartphones', Icons.smartphone, Color(0xFF3B82F6)),
    ProductCategory('Laptops', Icons.laptop_mac, Color(0xFF8B5CF6)),
    ProductCategory('Accessories', Icons.headphones, Color(0xFFEC4899)),
    ProductCategory('Tablets', Icons.tablet_mac, Color(0xFF0EA5E9)),
    ProductCategory('Smart Watches', Icons.watch, Color(0xFF1F2937)),
  ];

  static const List<Product> _defaultProducts = [
    Product(
      id: 1,
      name: 'iPhone 16',
      brand: 'Apple',
      category: 'Phones',
      price: 119900,
      discountPercent: 40,
      salePriceOverride: 79900,
      rating: 4.8,
      reviews: 1240,
      imageUrl: 'assets/images/products/product_1.jpg',
      description: 'Aerospace-grade titanium design, A18 Pro chip, 48MP Fusion camera system, and all-day battery life.',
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
      imageUrl: 'assets/images/products/product_2.jpg',
      description: 'Pro-grade 200MP camera, integrated S Pen, Dynamic AMOLED 2X display, and Galaxy AI tools.',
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
      imageUrl: 'assets/images/products/product_3.jpg',
      description: 'Supercharged by the M3 chip with a 13.6-inch Liquid Retina display, fanless silent design, and up to 18 hours of battery.',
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
      imageUrl: 'assets/images/products/product_4.jpg',
      description: 'Ultra-slim OLED gaming laptop powered by RTX graphics, high-refresh display, and precision CNC aluminum chassis.',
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
      imageUrl: 'assets/images/products/product_5.jpg',
      description: 'Industry-leading noise cancellation with 8 microphones, crystal-clear hands-free calling, and 30-hour battery.',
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
      price: 38900,
      discountPercent: 35,
      salePriceOverride: 24999,
      rating: 4.8,
      reviews: 3120,
      imageUrl: 'assets/images/products/product_6.jpg',
      description: 'H2 chip audio processing, Adaptive Transparency, Personalized Spatial Audio, and MagSafe USB-C charging case.',
      colors: [ProductColor('White', Color(0xFFF9FAFB))],
      isFeatured: true,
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
      imageUrl: 'assets/images/products/product_7.jpg',
      description: 'Thinnest Apple Watch ever with a wide-angle OLED display, sleep & workout tracking, and fast charging.',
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
      imageUrl: 'assets/images/products/product_8.jpg',
      description: 'Immersive haptic feedback, adaptive triggers, built-in microphone, and ergonomic two-tone design.',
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
      imageUrl: 'assets/images/products/product_9.jpg',
      description: '75% wireless mechanical keyboard with QMK/VIA support, hot-swappable switches, and PBT keycaps.',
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
      imageUrl: 'assets/images/products/product_10.jpg',
      description: 'Compact 3-port USB-C GaN charger capable of fast-charging laptops, tablets, and phones simultaneously.',
      colors: [
        ProductColor('Graphite', Color(0xFF374151)),
        ProductColor('Frost White', Color(0xFFF9FAFB)),
      ],
    ),
    Product(
      id: 11,
      name: 'Pixel 9 Pro',
      brand: 'Google',
      category: 'Phones',
      price: 99999,
      discountPercent: 10,
      rating: 4.7,
      reviews: 720,
      imageUrl: 'assets/images/products/product_11.jpg',
      description: 'Tensor G4 chip, triple pro camera with Super Res Zoom, Super Actua LTPO OLED display, and Gemini AI built in.',
      colors: [
        ProductColor('Obsidian', Color(0xFF1F2937)),
        ProductColor('Hazel', Color(0xFF6B7280)),
        ProductColor('Porcelain', Color(0xFFF3F4F6)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 12,
      name: 'OnePlus 13',
      brand: 'OnePlus',
      category: 'Phones',
      price: 69999,
      discountPercent: 14,
      rating: 4.6,
      reviews: 615,
      imageUrl: 'assets/images/products/product_12.jpg',
      description: 'Snapdragon flagship performance, 100W SuperVOOC fast charging, Hasselblad tuned triple camera, and 120Hz AMOLED.',
      colors: [
        ProductColor('Midnight Ocean', Color(0xFF1E3A8A)),
        ProductColor('Arctic Dawn', Color(0xFFE5E7EB)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 13,
      name: 'ThinkPad X1 Carbon',
      brand: 'Lenovo',
      category: 'Laptops',
      price: 149900,
      discountPercent: 12,
      rating: 4.8,
      reviews: 510,
      imageUrl: 'assets/images/products/product_13.jpg',
      description: 'Ultralight carbon-fiber business laptop with 14-inch anti-glare display, legendary keyboard, and all-day battery.',
      colors: [ProductColor('Deep Black', Color(0xFF111827))],
      isFeatured: true,
    ),
    Product(
      id: 14,
      name: 'JBL Flip 6 Speaker',
      brand: 'JBL',
      category: 'Audio',
      price: 11999,
      discountPercent: 25,
      rating: 4.7,
      reviews: 1890,
      imageUrl: 'assets/images/products/product_14.jpg',
      description: 'Portable IP67 waterproof Bluetooth speaker with 2-way speaker system, punchy bass, and 12 hours of playtime.',
      colors: [
        ProductColor('Squad Black', Color(0xFF1F2937)),
        ProductColor('Ocean Blue', Color(0xFF2563EB)),
        ProductColor('Fiery Red', Color(0xFFDC2626)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 15,
      name: 'Galaxy Watch 7',
      brand: 'Samsung',
      category: 'Watches',
      price: 29999,
      discountPercent: 15,
      rating: 4.6,
      reviews: 495,
      imageUrl: 'assets/images/products/product_15.jpg',
      description: 'Sapphire crystal glass, dual-frequency GPS, BioActive health sensor, and Galaxy AI wellness insights.',
      colors: [
        ProductColor('Green', Color(0xFF065F46)),
        ProductColor('Cream', Color(0xFFE5DFD3)),
      ],
    ),
    Product(
      id: 16,
      name: 'Garmin Fenix 8',
      brand: 'Garmin',
      category: 'Watches',
      price: 89990,
      discountPercent: 8,
      rating: 4.9,
      reviews: 320,
      imageUrl: 'assets/images/products/product_16.jpg',
      description: 'Rugged multisport GPS smartwatch with titanium bezel, built-in LED flashlight, offline topo maps, and 16-day battery.',
      colors: [
        ProductColor('Carbon Gray', Color(0xFF374151)),
        ProductColor('Solar Orange', Color(0xFFF59E0B)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 17,
      name: 'Logitech G Pro X Mouse',
      brand: 'Logitech',
      category: 'Gaming',
      price: 12995,
      discountPercent: 22,
      rating: 4.8,
      reviews: 1120,
      imageUrl: 'assets/images/products/product_17.jpg',
      description: 'Ultra-lightweight 60g wireless esports mouse with HERO 2 32K sensor, LIGHTSPEED wireless, and zero-additive PTFE feet.',
      colors: [
        ProductColor('Black', Color(0xFF111827)),
        ProductColor('White', Color(0xFFF9FAFB)),
        ProductColor('Magenta', Color(0xFFDB2777)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 18,
      name: 'MagSafe 10000mAh PowerBank',
      brand: 'Belkin',
      category: 'Accessories',
      price: 5499,
      discountPercent: 30,
      rating: 4.5,
      reviews: 740,
      imageUrl: 'assets/images/products/product_18.jpg',
      description: '15W Qi2 magnetic wireless power bank with foldable kickstand and 20W USB-C PD fast-charging port.',
      colors: [
        ProductColor('Space Black', Color(0xFF1F2937)),
        ProductColor('Cloud White', Color(0xFFF3F4F6)),
      ],
    ),
    Product(
      id: 19,
      name: 'Xiaomi 15 Ultra',
      brand: 'Xiaomi',
      category: 'Phones',
      price: 109999,
      discountPercent: 10,
      rating: 4.7,
      reviews: 430,
      imageUrl: 'assets/images/products/product_19.jpg',
      description: 'Leica quad-camera flagship with 200MP periscope telephoto, Snapdragon 8 Elite, and 90W HyperCharge.',
      colors: [
        ProductColor('Classic Black', Color(0xFF111827)),
        ProductColor('Silver Chrome', Color(0xFFD1D5DB)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 20,
      name: 'Dell XPS 14',
      brand: 'Dell',
      category: 'Laptops',
      price: 159990,
      discountPercent: 12,
      rating: 4.7,
      reviews: 390,
      imageUrl: 'assets/images/products/product_20.jpg',
      description: 'CNC machined aluminum ultrabook with 3.2K OLED InfinityEdge touch display and Intel Core Ultra performance.',
      colors: [
        ProductColor('Platinum', Color(0xFFE5E7EB)),
        ProductColor('Graphite', Color(0xFF374151)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 21,
      name: 'HP Spectre x360',
      brand: 'HP',
      category: 'Laptops',
      price: 139990,
      discountPercent: 15,
      rating: 4.6,
      reviews: 520,
      imageUrl: 'assets/images/products/product_21.jpg',
      description: '2-in-1 convertible laptop with 2.8K OLED touchscreen, rechargeable tilt pen, and Bang & Olufsen quad speakers.',
      colors: [
        ProductColor('Nightfall Black', Color(0xFF0F172A)),
        ProductColor('Slate Blue', Color(0xFF334155)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 22,
      name: 'Bose QuietComfort Ultra',
      brand: 'Bose',
      category: 'Audio',
      price: 35900,
      discountPercent: 18,
      rating: 4.8,
      reviews: 1410,
      imageUrl: 'assets/images/products/product_22.jpg',
      description: 'World-class spatialized audio and custom-tuned noise cancellation with plush leatherette ear cushions.',
      colors: [
        ProductColor('Black', Color(0xFF111827)),
        ProductColor('White Smoke', Color(0xFFE5E7EB)),
        ProductColor('Sandstone', Color(0xFFD6C7B2)),
      ],
      isFeatured: true,
    ),
    Product(
      id: 23,
      name: 'Nothing Ear (a)',
      brand: 'Nothing',
      category: 'Audio',
      price: 7999,
      discountPercent: 25,
      rating: 4.5,
      reviews: 940,
      imageUrl: 'assets/images/products/product_23.jpg',
      description: 'Iconic transparent design with 45dB smart active noise cancellation, Hi-Res LDAC audio, and 42.5-hour battery.',
      colors: [
        ProductColor('Yellow', Color(0xFFFACC15)),
        ProductColor('Black', Color(0xFF1F2937)),
        ProductColor('White', Color(0xFFF9FAFB)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 24,
      name: 'Amazfit GTR 4',
      brand: 'Amazfit',
      category: 'Watches',
      price: 16999,
      discountPercent: 20,
      rating: 4.5,
      reviews: 670,
      imageUrl: 'assets/images/products/product_24.jpg',
      description: '1.43-inch AMOLED smartwatch with dual-band GPS, Bluetooth calling, 150+ sports modes, and 14-day battery.',
      colors: [
        ProductColor('Superspeed Black', Color(0xFF111827)),
        ProductColor('Racetrack Grey', Color(0xFF6B7280)),
      ],
    ),
    Product(
      id: 25,
      name: 'Razer BlackShark V2 Pro',
      brand: 'Razer',
      category: 'Gaming',
      price: 18999,
      discountPercent: 16,
      rating: 4.7,
      reviews: 830,
      imageUrl: 'assets/images/products/product_25.jpg',
      description: 'Pro-grade wireless esports headset with TriForce Titanium 50mm drivers, HyperClear super wideband mic, and 70-hour battery.',
      colors: [
        ProductColor('Black', Color(0xFF111827)),
        ProductColor('White', Color(0xFFF9FAFB)),
      ],
      isBestSeller: true,
    ),
    Product(
      id: 26,
      name: 'SanDisk Extreme 1TB SSD',
      brand: 'SanDisk',
      category: 'Accessories',
      price: 10999,
      discountPercent: 28,
      rating: 4.8,
      reviews: 2340,
      imageUrl: 'assets/images/products/product_26.jpg',
      description: 'Rugged IP65 water- and dust-resistant portable NVMe SSD delivering up to 1050MB/s read speeds over USB-C.',
      colors: [
        ProductColor('Monterey', Color(0xFF1F2937)),
        ProductColor('Sky Blue', Color(0xFF0EA5E9)),
      ],
    ),
  ];

  static List<Product> get featured {
    final list = products.where((p) => p.isFeatured).toList();
    // Ensure iPhone 16 (id 1) and AirPods Pro 2 (id 6) lead Featured Products.
    const priorityIds = [1, 6];
    list.sort((a, b) {
      final ai = priorityIds.indexOf(a.id);
      final bi = priorityIds.indexOf(b.id);
      if (ai != -1 && bi != -1) return ai.compareTo(bi);
      if (ai != -1) return -1;
      if (bi != -1) return 1;
      return 0;
    });
    return list;
  }

  static List<Product> get specialOffers =>
      products.where((p) => p.hasDiscount).toList();

  static List<Product> get bestSellers =>
      products.where((p) => p.isBestSeller).toList();

  static bool matchesCategory(Product product, String selectedCategory) {
    final cat = product.category.toLowerCase();
    switch (selectedCategory.toLowerCase()) {
      case 'smartphones':
      case 'phones':
        return cat == 'phones' || cat == 'smartphones';
      case 'accessories':
        return cat == 'accessories' || cat == 'audio';
      case 'smart watches':
      case 'watches':
        return cat == 'watches' || cat == 'smart watches' || cat == 'mens watches' || cat == 'womens watches';
      default:
        return cat == selectedCategory.toLowerCase();
    }
  }

  static List<Product> byCategory(String category) =>
      products.where((p) => matchesCategory(p, category)).toList();
}

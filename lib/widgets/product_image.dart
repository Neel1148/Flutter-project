import 'package:flutter/material.dart';

/// Displays a product image from a bundled asset path or a network URL,
/// falling back to a local product asset (if [productId] is given) or an icon.
class ProductImage extends StatelessWidget {
  final String url;
  final int? productId;
  final BoxFit fit;
  final double iconSize;

  const ProductImage({
    super.key,
    required this.url,
    this.productId,
    this.fit = BoxFit.cover,
    this.iconSize = 24,
  });

  static const Color _blue = Color(0xFF2563EB);
  static const Color _bg = Color(0xFFEAF1FF);

  Widget _iconFallback() =>
      Center(child: Icon(Icons.devices, size: iconSize, color: _blue));

  Widget _assetFallback() {
    if (productId == null) return _iconFallback();
    return Image.asset(
      'assets/images/products/product_$productId.jpg',
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) => _iconFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return Container(color: _bg, child: _assetFallback());
    }

    if (trimmed.startsWith('assets/')) {
      return Container(
        color: _bg,
        child: Image.asset(
          trimmed,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stack) => _iconFallback(),
        ),
      );
    }

    return Container(
      color: _bg,
      child: Image.network(
        trimmed,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stack) => _assetFallback(),
      ),
    );
  }
}

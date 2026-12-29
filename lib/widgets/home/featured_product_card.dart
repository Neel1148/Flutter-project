import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/widgets/home/home_theme.dart';
import 'package:flutter_application_1/widgets/product_image.dart';

/// Static product card matching the Christmas screenshot:
/// red discount pill, heart toggle, product image (`iphone.png` / `airpods.png`
/// for the featured pair), title, `#E8192C` price, and struck-through price.
class FeaturedProductCard extends StatelessWidget {
  final Product product;
  final bool isWishlisted;
  final VoidCallback onTap;
  final VoidCallback onToggleWishlist;

  const FeaturedProductCard({
    super.key,
    required this.product,
    required this.isWishlisted,
    required this.onTap,
    required this.onToggleWishlist,
  });

  String? get _requestedFeaturedAsset {
    if (product.id == 1) return 'assets/images/iphone.png';
    if (product.id == 6) return 'assets/images/airpods.png';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final featuredAsset = _requestedFeaturedAsset;
    final theme = FestivalThemeManager.instance.currentTheme;
    final accent =
        theme.isFestival ? theme.accent : HomeDesignTokens.primaryRed;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.isFestival
                ? theme.cardBorderTint
                : const Color(0xFFF0ECF7),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C101828),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: const Color(0xFFF9F8FC),
                      padding: const EdgeInsets.all(8),
                      child: featuredAsset != null
                          ? LabelledAssetImage(
                              assetPath: featuredAsset,
                              placeholderLabel: 'Missing:\n$featuredAsset',
                              fit: BoxFit.contain,
                              darkSurface: false,
                            )
                          : ProductImage(
                              url: product.imageUrl,
                              productId: product.id,
                              fit: BoxFit.contain,
                              iconSize: 44,
                            ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${product.discountPercent}% OFF',
                          style: theme.uiTextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onToggleWishlist,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: isWishlisted
                              ? accent
                              : HomeDesignTokens.darkText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.uiTextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: HomeDesignTokens.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        formatPrice(product.discountedPrice),
                        style: theme.uiTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            formatPrice(product.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme
                                .uiTextStyle(
                                  fontSize: 10.5,
                                  color: HomeDesignTokens.mutedText,
                                )
                                .copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

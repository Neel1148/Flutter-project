import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/widgets/home/home_theme.dart';

/// "🎄 Shop by Category", "View All →", and 5 pastel tiles (54x50).
class CategoryStrip extends StatelessWidget {
  final List<ProductCategory> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelectCategory;
  final VoidCallback onViewAll;

  const CategoryStrip({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.onViewAll,
  });

  static const _pastelBgByName = <String, Color>{
    'smartphones': Color(0xFFEAF1FF),
    'laptops': Color(0xFFEFEAFE),
    'accessories': Color(0xFFFCE8F3),
    'tablets': Color(0xFFE6F6FE),
    'smart watches': Color(0xFFF5E9FB),
  };

  Color _tileBg(ProductCategory c) =>
      _pastelBgByName[c.name.toLowerCase()] ??
      c.color.withValues(alpha: 0.12);

  @override
  Widget build(BuildContext context) {
    final visibleCategories = categories.take(5).toList();
    final theme = FestivalThemeManager.instance.currentTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(
            children: [
              if (theme.isFestival) ...[
                Icon(theme.icon, size: 17, color: theme.accent),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  'Shop by Category',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.uiTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: HomeDesignTokens.darkText,
                  ),
                ),
              ),
              InkWell(
                onTap: onViewAll,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: theme.uiTextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: HomeDesignTokens.darkText,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: HomeDesignTokens.darkText,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final c in visibleCategories)
                _CategoryTile(
                  category: c,
                  pastelBg: _tileBg(c),
                  selected: selectedCategory == c.name,
                  onTap: () => onSelectCategory(
                    selectedCategory == c.name ? null : c.name,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final ProductCategory category;
  final Color pastelBg;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.pastelBg,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 66,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 50,
              decoration: BoxDecoration(
                color: selected ? HomeDesignTokens.primaryRed : pastelBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? HomeDesignTokens.primaryRed : Colors.white,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                category.icon,
                color: selected ? Colors.white : category.color,
                size: 24,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: HomeDesignTokens.poppins(
                fontSize: 10,
                height: 1.15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? HomeDesignTokens.primaryRed
                    : HomeDesignTokens.darkText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

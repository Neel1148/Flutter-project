import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/widgets/home/home_theme.dart';

/// Static pixel-matched Christmas hero header (344px tall) running behind the
/// top bar and search pill, with `hero_bg.png`, ribbon, promo copy, and
/// `character.png` on the right.
class HomeHeroSection extends StatelessWidget {
  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onWishlistTap;
  final VoidCallback onCartTap;
  final VoidCallback onShopNowTap;
  final int notificationCount;
  final int cartCount;
  final int activeDotIndex;

  const HomeHeroSection({
    super.key,
    required this.searchController,
    required this.query,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onMenuTap,
    required this.onNotificationsTap,
    required this.onWishlistTap,
    required this.onCartTap,
    required this.onShopNowTap,
    required this.notificationCount,
    required this.cartCount,
    this.activeDotIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) {
        final theme = FestivalThemeManager.instance.currentTheme;
        final heroAsset = theme.heroImageAsset;
        final accent =
            theme.isFestival ? theme.accent : HomeDesignTokens.primaryRed;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 344,
              width: 390,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // Festival hero background image or gradient
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: theme.headerGradient,
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: heroAsset != null
                          ? Image.asset(
                              heroAsset,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  // Foreground hero content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 12, 12),
                    child: Column(
                      children: [
                        _HeroTopBar(
                          onMenuTap: onMenuTap,
                          onNotificationsTap: onNotificationsTap,
                          onWishlistTap: onWishlistTap,
                          onCartTap: onCartTap,
                          notificationCount: notificationCount,
                          cartCount: cartCount,
                          accent: accent,
                        ),
                        const SizedBox(height: 12),
                        _HeroSearchBar(
                          controller: searchController,
                          query: query,
                          onChanged: onSearchChanged,
                          onClear: onClearSearch,
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Left: Festive ribbon, subtitle, badge, CTA
                              Expanded(
                                flex: 11,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (theme.isFestival)
                                      _FestiveRibbon(
                                        title: theme.bannerTitle,
                                        accent: accent,
                                        showSantaHat:
                                            theme.id == FestivalId.christmas,
                                        theme: theme,
                                      )
                                    else
                                      Text(
                                        theme.bannerTitle,
                                        style: theme.uiTextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(
                                      theme.bannerSubtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.uiTextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        height: 1.25,
                                      ).copyWith(
                                        shadows: const [
                                          Shadow(
                                            color: Colors.black45,
                                            blurRadius: 6,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (theme.isFestival) ...[
                                      const SizedBox(height: 7),
                                      _DiscountBadge(
                                        text: theme.offerBadgeText,
                                        accent: accent,
                                        theme: theme,
                                      ),
                                    ],
                                    const SizedBox(height: 9),
                                    _ShopNowButton(
                                      onTap: onShopNowTap,
                                      theme: theme,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 2),
                              // Right: Left clean for the anime character in heroAsset
                              const Expanded(
                                flex: 10,
                                child: SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Smooth bottom curve into page background
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.pageBg,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Page dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                final active = index == activeDotIndex;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: active ? accent : const Color(0xFFD0D5DD),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

class _HeroTopBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onWishlistTap;
  final VoidCallback onCartTap;
  final int notificationCount;
  final int cartCount;
  final Color accent;

  const _HeroTopBar({
    required this.onMenuTap,
    required this.onNotificationsTap,
    required this.onWishlistTap,
    required this.onCartTap,
    required this.notificationCount,
    required this.cartCount,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onMenuTap,
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.menu, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(7),
          ),
          child: const Icon(Icons.bolt, color: Colors.white, size: 17),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            'TechNova',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HomeDesignTokens.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        _HeaderIconBadge(
          icon: Icons.notifications_none_rounded,
          count: notificationCount,
          accent: accent,
          onTap: onNotificationsTap,
        ),
        const SizedBox(width: 6),
        _HeaderIconBadge(
          icon: Icons.favorite_border_rounded,
          count: 0,
          accent: accent,
          onTap: onWishlistTap,
        ),
        const SizedBox(width: 6),
        _HeaderIconBadge(
          icon: Icons.shopping_cart_outlined,
          count: cartCount,
          accent: accent,
          onTap: onCartTap,
        ),
      ],
    );
  }
}

class _HeaderIconBadge extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color accent;
  final VoidCallback onTap;

  const _HeaderIconBadge({
    required this.icon,
    required this.count,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Badge(
          isLabelVisible: count > 0,
          backgroundColor: accent,
          textColor: Colors.white,
          label: Text(
            '$count',
            style: HomeDesignTokens.poppins(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }
}

class _HeroSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _HeroSearchBar({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: HomeDesignTokens.poppins(
          fontSize: 12,
          color: HomeDesignTokens.darkText,
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Search phones, laptops, headphones...',
          hintStyle: HomeDesignTokens.poppins(
            fontSize: 11.5,
            color: HomeDesignTokens.mutedText,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 10, right: 6),
            child: Icon(
              Icons.search_rounded,
              color: HomeDesignTokens.mutedText,
              size: 18,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 34,
          ),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: HomeDesignTokens.mutedText,
                  ),
                  onPressed: onClear,
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }
}

class _FestiveRibbon extends StatelessWidget {
  final String title;
  final Color accent;
  final bool showSantaHat;
  final FestivalThemeData theme;

  const _FestiveRibbon({
    required this.title,
    required this.accent,
    required this.showSantaHat,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final words = title.trim().split(RegExp(r'\s+'));
    final firstLine = words.length > 1 ? words.first : '';
    final secondLine =
        words.length > 1 ? words.sublist(1).join(' ') : title;
    final darkShade = Color.lerp(accent, Colors.black, 0.24) ?? accent;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          angle: -0.04,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [accent, darkShade]),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: HomeDesignTokens.goldText.withValues(alpha: 0.55),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (firstLine.isNotEmpty)
                  Text(
                    firstLine,
                    style: theme.uiTextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                Text(
                  secondLine,
                  style: theme.uiTextStyle(
                    color: HomeDesignTokens.goldText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.08,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showSantaHat)
          Positioned(
            top: -10,
            left: -6,
            child: CustomPaint(
              size: const Size(24, 20),
              painter: _MiniHatPainter(),
            ),
          ),
      ],
    );
  }
}

class _MiniHatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cap = Path()
      ..moveTo(3, size.height - 4)
      ..quadraticBezierTo(size.width * 0.45, 0, size.width - 4, 6)
      ..lineTo(size.width - 5, size.height - 4)
      ..close();
    canvas.drawPath(cap, Paint()..color = const Color(0xFFDC2626));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, size.height - 6, size.width - 4, 5),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(size.width - 3, 6),
      3.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DiscountBadge extends StatelessWidget {
  final String text;
  final Color accent;
  final FestivalThemeData theme;

  const _DiscountBadge({
    required this.text,
    required this.accent,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'(\d+%)').firstMatch(text);
    final pct = match?.group(1);
    final parts = pct != null ? text.split(pct) : [text];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: HomeDesignTokens.goldText.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      child: pct != null
          ? RichText(
              maxLines: 1,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: parts[0],
                    style: theme.uiTextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: pct,
                    style: theme.uiTextStyle(
                      color: HomeDesignTokens.goldText,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (parts.length > 1)
                    TextSpan(
                      text: parts[1],
                      style: theme.uiTextStyle(
                        color: HomeDesignTokens.goldText,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            )
          : Text(
              text,
              style: theme.uiTextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _ShopNowButton extends StatelessWidget {
  final VoidCallback onTap;
  final FestivalThemeData theme;

  const _ShopNowButton({required this.onTap, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Shop Now',
                style: theme.uiTextStyle(
                  color: HomeDesignTokens.darkText,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 13,
                color: HomeDesignTokens.darkText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

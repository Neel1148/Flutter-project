import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/widgets/home/home_theme.dart';

/// Purple gradient banner (100px tall) with "Mega Electronics Sale",
/// "Up to 40% off on top gadgets", "Shop Now →", and styled gadget icons.
class MegaSaleBanner extends StatelessWidget {
  final VoidCallback onShopNow;

  const MegaSaleBanner({
    super.key,
    required this.onShopNow,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) {
        final theme = FestivalThemeManager.instance.currentTheme;
        final gradientColors = theme.bannerGradient;
        final primaryBannerColor = gradientColors.first;
        final subtitleText = theme.isFestival
            ? '${theme.offerBadgeText} on top gadgets'
            : 'Up to 40% off on top gadgets';

        return Container(
          constraints: const BoxConstraints(minHeight: 104),
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: theme.isFestival
                ? Border.all(
                    color: theme.secondaryAccent.withValues(alpha: 0.35),
                    width: 1,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: primaryBannerColor.withValues(alpha: 0.24),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (theme.isFestival) ...[
                Positioned(
                  right: 84,
                  top: -2,
                  child: Icon(
                    theme.icon,
                    size: 16,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                Positioned(
                  left: 140,
                  bottom: 0,
                  child: Icon(
                    Icons.auto_awesome,
                    size: 13,
                    color: theme.secondaryAccent.withValues(alpha: 0.45),
                  ),
                ),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (theme.isFestival && theme.promoChip.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              theme.promoChip,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.uiTextStyle(
                                color: theme.secondaryAccent,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                        ],
                        Text(
                          'Mega Electronics Sale',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.uiTextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.uiTextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: onShopNow,
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Shop Now',
                                    style: theme.uiTextStyle(
                                      color: primaryBannerColor,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 12,
                                    color: primaryBannerColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Icon(
                            Icons.watch_rounded,
                            size: 52,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                        Positioned(
                          left: 4,
                          bottom: 4,
                          child: Icon(
                            Icons.headphones_rounded,
                            size: 46,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        if (theme.isFestival)
                          Positioned(
                            right: -2,
                            bottom: 0,
                            child: Icon(
                              Icons.card_giftcard_rounded,
                              size: 24,
                              color: theme.secondaryAccent,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/widgets/festival_mascot.dart';

/// Seamless full-bleed festival hero section that sits directly below the
/// search bar inside the unified festive header gradient, ending in a
/// snow-dusted / festive wave edge.
class FestivalBanner extends StatefulWidget {
  final VoidCallback? onShopNow;
  final FestivalMascotController? mascotController;

  const FestivalBanner({
    super.key,
    this.onShopNow,
    this.mascotController,
  });

  @override
  State<FestivalBanner> createState() => _FestivalBannerState();
}

class _FestivalBannerState extends State<FestivalBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<Offset> _slideIn;
  late final FestivalMascotController _ownMascotController;
  bool _showSpeech = false;

  FestivalMascotController get _mascot =>
      widget.mascotController ?? _ownMascotController;

  @override
  void initState() {
    super.initState();
    _ownMascotController = FestivalMascotController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _slideIn = Tween<Offset>(
      begin: const Offset(0.55, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _playEntranceSequence();
  }

  Future<void> _playEntranceSequence() async {
    _mascot.setState(MascotState.walk);
    await _entranceController.forward();
    if (!mounted) return;
    await _mascot.trigger(
      MascotState.wave,
      duration: const Duration(milliseconds: 1700),
    );
  }

  void _reactToTap() {
    setState(() => _showSpeech = true);
    _mascot.trigger(
      MascotState.celebrate,
      duration: const Duration(milliseconds: 1900),
    );
    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _showSpeech = false);
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _ownMascotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) {
        final theme = FestivalThemeManager.instance.currentTheme;
        if (!theme.isFestival) return const SizedBox.shrink();

        final isChristmas = theme.id == FestivalId.christmas;
        final hasHeroArt = theme.heroImageAsset != null;

        return GestureDetector(
          onTap: _reactToTap,
          child: SizedBox(
            width: double.infinity,
            child: Stack(
              children: [
                // Background festive art for themes without a dedicated hero illustration
                if (!hasHeroArt)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HeroArtPainter(
                        theme: theme,
                        pageBg: theme.pageBg,
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    hasHeroArt ? 10 : 12,
                    8,
                    hasHeroArt ? 34 : 28,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Festive ribbon/title, subtitle, OFF badge, Shop Now pill
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasHeroArt)
                              _FestiveRibbonTitle(
                                title: theme.bannerTitle,
                                accent: theme.accent,
                                showSantaHat: isChristmas,
                              )
                            else
                              Text(
                                theme.bannerTitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black38,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              theme.bannerSubtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.94),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black45,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            _OfferHighlightBadge(
                              text: theme.offerBadgeText,
                              accent: theme.accent,
                            ),
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: () {
                                _mascot.trigger(MascotState.point);
                                widget.onShopNow?.call();
                              },
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.18,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Shop Now',
                                      style: TextStyle(
                                        color: theme.primaryDark,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: theme.primaryDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Right: When hero artwork is active, the full-bleed illustration renders the chibi character;
                      // otherwise render the animated FestivalMascot.
                      Expanded(
                        flex: 5,
                        child: hasHeroArt
                            ? SizedBox(
                                height: 168,
                                child: _showSpeech
                                    ? Align(
                                        alignment: Alignment.topLeft,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black26,
                                                blurRadius: 6,
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            theme.mascotGreeting,
                                            style: TextStyle(
                                              color: theme.primaryDark,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      )
                                    : null,
                              )
                            : Stack(
                                alignment: Alignment.bottomCenter,
                                clipBehavior: Clip.none,
                                children: [
                                  SlideTransition(
                                    position: _slideIn,
                                    child: FestivalMascot(
                                      size: 142,
                                      controller: _mascot,
                                      onTap: _reactToTap,
                                    ),
                                  ),
                                  if (_showSpeech)
                                    Positioned(
                                      top: -2,
                                      left: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          theme.mascotGreeting,
                                          style: TextStyle(
                                            color: theme.primaryDark,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FestiveRibbonTitle extends StatelessWidget {
  final String title;
  final Color accent;
  final bool showSantaHat;
  const _FestiveRibbonTitle({
    required this.title,
    required this.accent,
    this.showSantaHat = false,
  });

  @override
  Widget build(BuildContext context) {
    final words = title.trim().split(RegExp(r'\s+'));
    final firstLine = words.length > 1 ? words.first : '';
    final secondLine =
        words.length > 1 ? words.sublist(1).join(' ') : title;
    final darkShade = Color.lerp(accent, Colors.black, 0.22) ?? accent;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          angle: -0.04,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, darkShade],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFFDE047).withValues(alpha: 0.45),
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
              children: [
                if (firstLine.isNotEmpty)
                  Text(
                    firstLine,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                Text(
                  secondLine,
                  style: const TextStyle(
                    color: Color(0xFFFDE047),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.08,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showSantaHat)
          Positioned(
            top: -11,
            left: -6,
            child: CustomPaint(
              size: const Size(26, 22),
              painter: _MiniSantaHatPainter(),
            ),
          ),
      ],
    );
  }
}

class _MiniSantaHatPainter extends CustomPainter {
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

class _OfferHighlightBadge extends StatelessWidget {
  final String text;
  final Color accent;
  const _OfferHighlightBadge({required this.text, required this.accent});

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'(\d+%)').firstMatch(text);
    final pct = match?.group(1);
    final parts = pct != null ? text.split(pct) : [text];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accent, const Color(0xFFB91C1C)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFFDE047).withValues(alpha: 0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: pct != null
          ? RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(text: parts[0]),
                  TextSpan(
                    text: pct,
                    style: const TextStyle(
                      color: Color(0xFFFDE047),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (parts.length > 1) TextSpan(text: parts[1]),
                ],
              ),
            )
          : Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _HeroArtPainter extends CustomPainter {
  final FestivalThemeData theme;
  final Color pageBg;

  const _HeroArtPainter({required this.theme, required this.pageBg});

  @override
  void paint(Canvas canvas, Size size) {
    if (theme.animationStyle == FestivalAnimationStyle.snowflakes) {
      // Left edge pine tree peeking in
      final leftTree = Path()
        ..moveTo(14, 24)
        ..lineTo(-14, size.height - 16)
        ..lineTo(42, size.height - 16)
        ..close();
      canvas.drawPath(
        leftTree,
        Paint()..color = const Color(0xFF064E3B).withValues(alpha: 0.65),
      );

      // Glowing Christmas tree silhouette on right
      final tree = Path()
        ..moveTo(size.width - 58, 12)
        ..lineTo(size.width - 108, size.height - 16)
        ..lineTo(size.width - 8, size.height - 16)
        ..close();
      canvas.drawPath(
        tree,
        Paint()..color = const Color(0xFF064E3B).withValues(alpha: 0.72),
      );
      // Tree ornaments
      for (final (pos, col) in [
        (Offset(size.width - 66, 46), const Color(0xFFEF4444)),
        (Offset(size.width - 48, 62), const Color(0xFFFDE047)),
        (Offset(size.width - 74, 82), const Color(0xFFFDE047)),
        (Offset(size.width - 52, 96), const Color(0xFFEF4444)),
        (Offset(size.width - 84, 114), const Color(0xFF38BDF8)),
      ]) {
        canvas.drawCircle(pos, 3.2, Paint()..color = col.withValues(alpha: 0.9));
      }
      // Tree star glow
      canvas.drawCircle(
        Offset(size.width - 58, 12),
        10,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        Offset(size.width - 58, 12),
        5,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.95),
      );

      // Cute snowman on far right
      final snow = Paint()..color = Colors.white.withValues(alpha: 0.95);
      canvas.drawCircle(Offset(size.width - 24, size.height - 28), 15, snow);
      canvas.drawCircle(Offset(size.width - 24, size.height - 48), 10.5, snow);
      // Snowman eyes & carrot nose
      final eyePaint = Paint()..color = const Color(0xFF1E293B);
      canvas.drawCircle(Offset(size.width - 27, size.height - 50), 1.3, eyePaint);
      canvas.drawCircle(Offset(size.width - 21, size.height - 50), 1.3, eyePaint);
      canvas.drawCircle(
        Offset(size.width - 24, size.height - 47),
        1.6,
        Paint()..color = const Color(0xFFF97316),
      );
      // Top hat
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(size.width - 24, size.height - 60),
          width: 14,
          height: 9,
        ),
        eyePaint,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(size.width - 24, size.height - 56),
          width: 20,
          height: 3,
        ),
        eyePaint,
      );
      // Red scarf on snowman
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(size.width - 24, size.height - 39),
            width: 16,
            height: 4.5,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFDC2626),
      );

      // Wrapped red & gold gift boxes on snow (bottom-left & bottom-right)
      void drawGift(Offset topLeft, double w, double h) {
        final rect = Rect.fromLTWH(topLeft.dx, topLeft.dy, w, h);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()..color = const Color(0xFFDC2626),
        );
        final ribbon = Paint()..color = const Color(0xFFFDE047);
        canvas.drawRect(
          Rect.fromLTWH(topLeft.dx + w / 2 - 1.5, topLeft.dy, 3, h),
          ribbon,
        );
        canvas.drawRect(
          Rect.fromLTWH(topLeft.dx, topLeft.dy + h / 2 - 1.5, w, 3),
          ribbon,
        );
      }

      drawGift(Offset(14, size.height - 28), 18, 15);
      drawGift(Offset(size.width - 42, size.height - 26), 16, 13);

      // Subtle snowflakes & warm sparkles
      final flake = Paint()..color = Colors.white.withValues(alpha: 0.55);
      for (final p in [
        Offset(size.width * 0.42, 16),
        Offset(size.width * 0.52, 42),
        Offset(size.width * 0.14, size.height - 34),
        Offset(size.width * 0.46, size.height - 38),
        Offset(size.width * 0.28, 22),
      ]) {
        canvas.drawCircle(p, 2.2, flake);
      }
      final goldSpark = Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.75);
      for (final p in [
        Offset(size.width * 0.36, 54),
        Offset(size.width * 0.56, 20),
      ]) {
        canvas.drawCircle(p, 2.0, goldSpark);
      }
    } else {
      // Subtle festive glow circles for other festivals
      canvas.drawCircle(
        Offset(size.width - 42, size.height * 0.35),
        46,
        Paint()..color = Colors.white.withValues(alpha: 0.08),
      );
      canvas.drawCircle(
        Offset(size.width * 0.15, size.height * 0.2),
        28,
        Paint()..color = Colors.white.withValues(alpha: 0.06),
      );
    }

    // Undulating snow / smooth wave bottom edge transitioning into pageBg
    final wave = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height - 14)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height - 24,
        size.width * 0.48,
        size.height - 12,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height - 2,
        size.width,
        size.height - 16,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(wave, Paint()..color = pageBg);
  }

  @override
  bool shouldRepaint(covariant _HeroArtPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id || oldDelegate.pageBg != pageBg;
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All supported festival themes plus `none` (TechNova default).
enum FestivalId {
  none,
  diwali,
  holi,
  navratri,
  uttarayan,
  ganeshChaturthi,
  rakshaBandhan,
  independenceDay,
  republicDay,
  christmas,
  newYear,
  valentinesDay,
  eid,
}

enum FestivalAnimationStyle {
  none,
  diyas,
  snowflakes,
  holiPowder,
  fireworks,
  hearts,
  navratri,
  kites,
  ganesh,
  rakhi,
  tricolour,
  crescentLanterns,
}

/// Visual tokens and Material [ThemeData] builder for a festival or default theme.
class FestivalThemeData {
  final FestivalId id;
  final String name;
  final String subtitle;
  final String bannerTitle;
  final String bannerSubtitle;
  final String promoChip;
  final String offerBadgeText;
  final String mascotGreeting;
  final IconData icon;
  final Color primaryDark;
  final Color headerGradientEnd;
  final Color accent;
  final Color secondaryAccent;
  final Color pageBg;
  final Color cardBorderTint;
  final List<Color> bannerGradient;
  final List<Color> particleColors;
  final FestivalAnimationStyle animationStyle;
  final String? heroImageAsset;
  final bool isIndian;

  const FestivalThemeData({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.bannerTitle,
    required this.bannerSubtitle,
    required this.promoChip,
    this.offerBadgeText = 'Up to 40% OFF',
    this.mascotGreeting = 'Happy Shopping!',
    required this.icon,
    required this.primaryDark,
    required this.headerGradientEnd,
    required this.accent,
    required this.secondaryAccent,
    required this.pageBg,
    required this.cardBorderTint,
    required this.bannerGradient,
    required this.particleColors,
    required this.animationStyle,
    this.heroImageAsset,
    this.isIndian = false,
  });

  bool get isFestival => id != FestivalId.none;

  List<Color> get headerGradient => [primaryDark, headerGradientEnd];

  /// Festival-tailored UI font style for headings, category labels, and badges.
  TextStyle uiTextStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
    switch (id) {
      case FestivalId.christmas:
      case FestivalId.newYear:
      case FestivalId.valentinesDay:
        return GoogleFonts.poppins(textStyle: base);
      case FestivalId.diwali:
      case FestivalId.ganeshChaturthi:
      case FestivalId.navratri:
        return GoogleFonts.outfit(textStyle: base);
      case FestivalId.holi:
      case FestivalId.uttarayan:
      case FestivalId.rakshaBandhan:
        return GoogleFonts.nunito(textStyle: base);
      case FestivalId.eid:
        return GoogleFonts.plusJakartaSans(textStyle: base);
      case FestivalId.independenceDay:
      case FestivalId.republicDay:
        return GoogleFonts.montserrat(textStyle: base);
      case FestivalId.none:
        return GoogleFonts.lato(textStyle: base);
    }
  }

  ThemeData toThemeData() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
      primary: accent,
      secondary: secondaryAccent,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBg,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: accent.withValues(alpha: 0.14),
      ),
    );
  }

  /// Exact original TechNova theme.
  static const FestivalThemeData defaultTheme = FestivalThemeData(
    id: FestivalId.none,
    name: 'Default (TechNova)',
    subtitle: 'Original TechNova look',
    bannerTitle: 'TechNova Store',
    bannerSubtitle: 'Top electronics & smart gadgets',
    promoChip: '',
    icon: Icons.bolt,
    primaryDark: Color(0xFF101828),
    headerGradientEnd: Color(0xFF1D3A8A),
    accent: Color(0xFF2563EB),
    secondaryAccent: Color(0xFF38BDF8),
    pageBg: Color(0xFFF5F7FB),
    cardBorderTint: Color(0xFFE4E7EC),
    bannerGradient: [Color(0xFF2563EB), Color(0xFF38BDF8)],
    particleColors: [],
    animationStyle: FestivalAnimationStyle.none,
  );

  static const List<FestivalThemeData> festivals = [
    // ---------------- Indian Festivals ----------------
    FestivalThemeData(
      id: FestivalId.diwali,
      name: 'Diwali',
      subtitle: 'Festival of Lights — Gold, Purple & Warm Orange',
      bannerTitle: 'Happy Diwali!',
      bannerSubtitle: 'Biggest Festival of Lights Electronics Sale!',
      promoChip: 'DIWALI SALE',
      offerBadgeText: 'Up to 50% OFF',
      mascotGreeting: 'Shubh Deepavali!',
      icon: Icons.wb_sunny_rounded,
      primaryDark: Color(0xFF2E1065),
      headerGradientEnd: Color(0xFF6B21A8),
      accent: Color(0xFFEA580C),
      secondaryAccent: Color(0xFFF59E0B),
      pageBg: Color(0xFFFFFBF2),
      cardBorderTint: Color(0xFFFDE68A),
      bannerGradient: [Color(0xFF6B21A8), Color(0xFFEA580C)],
      particleColors: [
        Color(0xFFF59E0B),
        Color(0xFFFBBF24),
        Color(0xFFEA580C),
        Color(0xFFA855F7),
      ],
      animationStyle: FestivalAnimationStyle.diyas,
      heroImageAsset: 'assets/images/diwali_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.holi,
      name: 'Holi',
      subtitle: 'Festival of Colours — Pink, Yellow & Blue',
      bannerTitle: 'Happy Holi!',
      bannerSubtitle: 'Splash into colourful tech offers!',
      promoChip: 'HOLI SPECIAL',
      offerBadgeText: 'Up to 45% OFF',
      mascotGreeting: 'Holi Hai!',
      icon: Icons.palette_outlined,
      primaryDark: Color(0xFF4A044E),
      headerGradientEnd: Color(0xFF9D174D),
      accent: Color(0xFFEC4899),
      secondaryAccent: Color(0xFF0EA5E9),
      pageBg: Color(0xFFFFF7FB),
      cardBorderTint: Color(0xFFFBCFE8),
      bannerGradient: [Color(0xFFEC4899), Color(0xFF0EA5E9)],
      particleColors: [
        Color(0xFFEC4899),
        Color(0xFFEAB308),
        Color(0xFF0EA5E9),
        Color(0xFF8B5CF6),
        Color(0xFF10B981),
      ],
      animationStyle: FestivalAnimationStyle.holiPowder,
      heroImageAsset: 'assets/images/holi_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.navratri,
      name: 'Navratri',
      subtitle: 'Nine Nights — Crimson Red, Orange & Gold',
      bannerTitle: 'Shubh Navratri!',
      bannerSubtitle: 'Celebrate Garba nights with festive discounts',
      promoChip: 'NAVRATRI',
      offerBadgeText: 'Up to 40% OFF',
      mascotGreeting: 'Jai Mata Di!',
      icon: Icons.auto_awesome,
      primaryDark: Color(0xFF450A0A),
      headerGradientEnd: Color(0xFF991B1B),
      accent: Color(0xFFEA580C),
      secondaryAccent: Color(0xFFFBBF24),
      pageBg: Color(0xFFFFF8F5),
      cardBorderTint: Color(0xFFFED7AA),
      bannerGradient: [Color(0xFFB91C1C), Color(0xFFF97316)],
      particleColors: [
        Color(0xFFEF4444),
        Color(0xFFF97316),
        Color(0xFFFBBF24),
      ],
      animationStyle: FestivalAnimationStyle.navratri,
      heroImageAsset: 'assets/images/navratri_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.uttarayan,
      name: 'Uttarayan',
      subtitle: 'Kite Festival — Sky Blue, Vibrant Orange & Yellow',
      bannerTitle: 'Happy Uttarayan!',
      bannerSubtitle: 'Soar high with Makar Sankranti tech deals!',
      promoChip: 'KITE FEST',
      offerBadgeText: 'Up to 40% OFF',
      mascotGreeting: 'Kai Po Che!',
      icon: Icons.air_rounded,
      primaryDark: Color(0xFF0C4A6E),
      headerGradientEnd: Color(0xFF0284C7),
      accent: Color(0xFFF97316),
      secondaryAccent: Color(0xFFFACC15),
      pageBg: Color(0xFFF0F9FF),
      cardBorderTint: Color(0xFFBAE6FD),
      bannerGradient: [Color(0xFF0284C7), Color(0xFFF97316)],
      particleColors: [
        Color(0xFF38BDF8),
        Color(0xFFF97316),
        Color(0xFFFACC15),
        Color(0xFFEC4899),
      ],
      animationStyle: FestivalAnimationStyle.kites,
      heroImageAsset: 'assets/images/uttarayan_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.ganeshChaturthi,
      name: 'Ganesh Chaturthi',
      subtitle: 'Auspicious Saffron, Orange & Gold',
      bannerTitle: 'Ganpati Bappa Morya!',
      bannerSubtitle: 'Auspicious festive offers on top gadgets',
      promoChip: 'FESTIVE',
      icon: Icons.temple_hindu_outlined,
      primaryDark: Color(0xFF431407),
      headerGradientEnd: Color(0xFF9A3412),
      accent: Color(0xFFEA580C),
      secondaryAccent: Color(0xFFF59E0B),
      pageBg: Color(0xFFFFF9F3),
      cardBorderTint: Color(0xFFFDE68A),
      bannerGradient: [Color(0xFFC2410C), Color(0xFFF59E0B)],
      particleColors: [
        Color(0xFFF97316),
        Color(0xFFF59E0B),
        Color(0xFFFDE047),
      ],
      animationStyle: FestivalAnimationStyle.ganesh,
      heroImageAsset: 'assets/images/ganesh_chaturthi_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.rakshaBandhan,
      name: 'Raksha Bandhan',
      subtitle: 'Pink, Royal Purple & Gold',
      bannerTitle: 'Happy Raksha Bandhan!',
      bannerSubtitle: 'Thoughtful tech gifts for your siblings',
      promoChip: 'RAKHI GIFTS',
      icon: Icons.card_giftcard_outlined,
      primaryDark: Color(0xFF4C0519),
      headerGradientEnd: Color(0xFF831843),
      accent: Color(0xFFDB2777),
      secondaryAccent: Color(0xFFF59E0B),
      pageBg: Color(0xFFFFF5F8),
      cardBorderTint: Color(0xFFFBCFE8),
      bannerGradient: [Color(0xFF831843), Color(0xFFDB2777)],
      particleColors: [
        Color(0xFFEC4899),
        Color(0xFFA855F7),
        Color(0xFFF59E0B),
      ],
      animationStyle: FestivalAnimationStyle.rakhi,
      heroImageAsset: 'assets/images/raksha_bandhan_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.independenceDay,
      name: 'Independence Day',
      subtitle: 'Tricolour — Saffron, White & India Green',
      bannerTitle: 'Happy Independence Day!',
      bannerSubtitle: 'Freedom Sale — Special tricolour deals',
      promoChip: 'FREEDOM SALE',
      icon: Icons.flag_outlined,
      primaryDark: Color(0xFF0F172A),
      headerGradientEnd: Color(0xFF1E3A8A),
      accent: Color(0xFFEA580C),
      secondaryAccent: Color(0xFF16A34A),
      pageBg: Color(0xFFF8FAFC),
      cardBorderTint: Color(0xFFE2E8F0),
      bannerGradient: [Color(0xFFFF9933), Color(0xFF138808)],
      particleColors: [
        Color(0xFFFF9933),
        Color(0xFFFFFFFF),
        Color(0xFF138808),
      ],
      animationStyle: FestivalAnimationStyle.tricolour,
      heroImageAsset: 'assets/images/republic_day_hero_bg.jpg',
      isIndian: true,
    ),
    FestivalThemeData(
      id: FestivalId.republicDay,
      name: 'Republic Day',
      subtitle: 'Indian Tricolour Celebration',
      bannerTitle: 'Happy Republic Day!',
      bannerSubtitle: 'Celebrate 26th Jan with Grand Tech Offers',
      promoChip: 'REPUBLIC SALE',
      icon: Icons.outlined_flag,
      primaryDark: Color(0xFF0C1E3E),
      headerGradientEnd: Color(0xFF134E4A),
      accent: Color(0xFF15803D),
      secondaryAccent: Color(0xFFFF9933),
      pageBg: Color(0xFFF6FAF9),
      cardBorderTint: Color(0xFFD1FAE5),
      bannerGradient: [Color(0xFF1E3A8A), Color(0xFF138808)],
      particleColors: [
        Color(0xFFFF9933),
        Color(0xFFFFFFFF),
        Color(0xFF138808),
      ],
      animationStyle: FestivalAnimationStyle.tricolour,
      heroImageAsset: 'assets/images/republic_day_hero_bg.jpg',
      isIndian: true,
    ),

    // ---------------- International Festivals ----------------
    FestivalThemeData(
      id: FestivalId.christmas,
      name: 'Christmas',
      subtitle: 'Evergreen, Festive Red, Snow & Lights',
      bannerTitle: 'Merry Christmas!',
      bannerSubtitle: 'Biggest Electronics Sale of the Year!',
      promoChip: 'XMAS SALE',
      offerBadgeText: 'Up to 50% OFF',
      mascotGreeting: 'Merry Christmas!',
      icon: Icons.park_outlined,
      primaryDark: Color(0xFF03291C),
      headerGradientEnd: Color(0xFF0A4F35),
      accent: Color(0xFFEF4444),
      secondaryAccent: Color(0xFFFBBF24),
      pageBg: Color(0xFFF8FAFC),
      cardBorderTint: Color(0xFFE4E7EC),
      bannerGradient: [Color(0xFF0B4F36), Color(0xFF146B49)],
      particleColors: [
        Color(0xFFFFFFFF),
        Color(0xFFE0F2FE),
        Color(0xFFFBBF24),
      ],
      animationStyle: FestivalAnimationStyle.snowflakes,
      heroImageAsset: 'assets/images/christmas_hero_bg.jpg',
    ),
    FestivalThemeData(
      id: FestivalId.newYear,
      name: 'New Year',
      subtitle: 'Midnight Black, Gold & Silver Fireworks',
      bannerTitle: 'Happy New Year!',
      bannerSubtitle: 'Ring in the new year with exclusive tech drops',
      promoChip: 'NEW YEAR',
      offerBadgeText: 'Up to 45% OFF',
      mascotGreeting: 'Happy New Year!',
      icon: Icons.celebration_outlined,
      primaryDark: Color(0xFF09090B),
      headerGradientEnd: Color(0xFF27272A),
      accent: Color(0xFFD97706),
      secondaryAccent: Color(0xFF94A3B8),
      pageBg: Color(0xFFF8FAFC),
      cardBorderTint: Color(0xFFE2E8F0),
      bannerGradient: [Color(0xFF18181B), Color(0xFFD97706)],
      particleColors: [
        Color(0xFFFBBF24),
        Color(0xFFE2E8F0),
        Color(0xFFF59E0B),
      ],
      animationStyle: FestivalAnimationStyle.fireworks,
      heroImageAsset: 'assets/images/new_year_hero_bg.jpg',
    ),
    FestivalThemeData(
      id: FestivalId.valentinesDay,
      name: "Valentine's Day",
      subtitle: 'Romantic Pink, Crimson Red & Hearts',
      bannerTitle: "Happy Valentine's Day!",
      bannerSubtitle: 'Gift something special to someone you love',
      promoChip: 'LOVE DEALS',
      offerBadgeText: 'Up to 35% OFF',
      mascotGreeting: 'With Love!',
      icon: Icons.favorite_outline_rounded,
      primaryDark: Color(0xFF4C0519),
      headerGradientEnd: Color(0xFF9F1239),
      accent: Color(0xFFE11D48),
      secondaryAccent: Color(0xFFFB7185),
      pageBg: Color(0xFFFFF5F7),
      cardBorderTint: Color(0xFFFECDD3),
      bannerGradient: [Color(0xFFBE123C), Color(0xFFFB7185)],
      particleColors: [
        Color(0xFFE11D48),
        Color(0xFFFB7185),
        Color(0xFFF43F5E),
      ],
      animationStyle: FestivalAnimationStyle.hearts,
      heroImageAsset: 'assets/images/valentines_day_hero_bg.jpg',
    ),
    FestivalThemeData(
      id: FestivalId.eid,
      name: 'Eid Mubarak',
      subtitle: 'Emerald Green, Crescent Moon & Warm Gold',
      bannerTitle: 'Eid Mubarak!',
      bannerSubtitle: 'Celebrate Eid with gleaming festive tech offers',
      promoChip: 'EID SPECIAL',
      offerBadgeText: 'Up to 45% OFF',
      mascotGreeting: 'Eid Mubarak!',
      icon: Icons.nights_stay_outlined,
      primaryDark: Color(0xFF022C22),
      headerGradientEnd: Color(0xFF065F46),
      accent: Color(0xFF059669),
      secondaryAccent: Color(0xFFFBBF24),
      pageBg: Color(0xFFF2FBF7),
      cardBorderTint: Color(0xFFA7F3D0),
      bannerGradient: [Color(0xFF064E3B), Color(0xFF059669)],
      particleColors: [
        Color(0xFFFBBF24),
        Color(0xFFFDE68A),
        Color(0xFF34D399),
      ],
      animationStyle: FestivalAnimationStyle.crescentLanterns,
      heroImageAsset: 'assets/images/eid_hero_bg.jpg',
    ),
  ];

  static FestivalThemeData byId(FestivalId id) {
    if (id == FestivalId.none) return defaultTheme;
    return festivals.firstWhere((f) => f.id == id, orElse: () => defaultTheme);
  }
}

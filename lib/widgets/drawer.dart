import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_decoration.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_services.dart';
import 'package:flutter_application_1/utils/api_config.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/notification_store.dart';
import 'package:flutter_application_1/utils/routes.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  // Fallback / base neutral colors
  static const Color navy = Color(0xFF101828);
  static const Color greyText = Color(0xFF667085);
  static const Color fieldGrey = Color(0xFFF2F4F9);

  // Close the drawer first, then open the page.
  void go(BuildContext context, String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  // For pages that are not built yet: close the drawer and show a message.
  // When you create a page later, replace soon(...) with Navigator.pushNamed.
  void soon(BuildContext context, String title) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text("$title - coming soon")));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) {
        final festival = FestivalThemeManager.instance.currentTheme;
        final activeDark = festival.primaryDark;
        final activeAccent = festival.accent;
        final activeSecondary = festival.secondaryAccent;

        return Drawer(
          backgroundColor: activeDark,
          child: Column(
            children: [
              // ---------- Festival-aware Header ----------
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: festival.headerGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    // Animated festival particles when a festival is active
                    const Positioned.fill(
                      child: FestivalDecorationOverlay(particleCount: 14),
                    ),

                    // Decorative ambient glow + icon
                    Positioned(
                      right: -14,
                      top: MediaQuery.of(context).padding.top + 8,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeSecondary.withValues(alpha: 0.18),
                          border: Border.all(
                            color: activeSecondary.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          festival.isFestival
                              ? festival.icon
                              : Icons.laptop_mac,
                          size: 46,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        MediaQuery.of(context).padding.top + 18,
                        20,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Brand row + optional festival pill
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: activeAccent,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: activeAccent.withValues(
                                        alpha: 0.4,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.bolt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "TechNova",
                                style: festival.uiTextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),

                          if (festival.isFestival) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: activeSecondary.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    festival.icon,
                                    size: 14,
                                    color: activeSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    festival.mascotGreeting,
                                    style: festival.uiTextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // User info
                          ValueListenableBuilder<Map<String, dynamic>?>(
                            valueListenable: ApiService.instance.userNotifier,
                            builder: (context, user, _) {
                              final photoUrl = ApiConfig.resolveUrl(
                                user?['photo'] as String?,
                              );
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          activeSecondary,
                                          activeAccent,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: Image.network(
                                        photoUrl,
                                        width: 68,
                                        height: 68,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) =>
                                            Container(
                                          width: 68,
                                          height: 68,
                                          color: Colors.white,
                                          child: Icon(
                                            Icons.person,
                                            size: 38,
                                            color: activeAccent,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    (user?['name'] as String?) ?? "Guest",
                                    style: festival.uiTextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    (user?['email'] as String?) ?? "",
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.82,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- Rounded Festival-tinted Sheet ----------
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: festival.pageBg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                            children: [
                              sectionLabel("SHOP", festival),
                              menuItem(
                                icon: Icons.home_outlined,
                                title: "Home",
                                selected: true,
                                festival: festival,
                                onTap: () => Navigator.pop(context),
                              ),
                              menuItem(
                                icon: Icons.inventory_2_outlined,
                                title: "My Orders",
                                festival: festival,
                                onTap: () => go(context, MyRoutes.ordersRoute),
                              ),
                              // Rebuilds by itself when the cart changes (live badge).
                              ListenableBuilder(
                                listenable: CartStore.instance,
                                builder: (context, _) => menuItem(
                                  icon: Icons.shopping_cart_outlined,
                                  title: "My Cart",
                                  badge: CartStore.instance.cartCount,
                                  festival: festival,
                                  onTap: () => go(context, MyRoutes.cartRoute),
                                ),
                              ),
                              menuItem(
                                icon: Icons.favorite_border,
                                title: "My Wishlist",
                                festival: festival,
                                onTap: () => soon(context, "My Wishlist"),
                              ),
                              menuItem(
                                icon: Icons.grid_view_outlined,
                                title: "Categories",
                                festival: festival,
                                onTap: () => soon(context, "Categories"),
                              ),
                              sectionLabel("ACCOUNT", festival),
                              ListenableBuilder(
                                listenable: NotificationStore.instance,
                                builder: (context, _) => menuItem(
                                  icon: Icons.notifications_none,
                                  title: "Notifications",
                                  badge: NotificationStore.instance.unreadCount,
                                  festival: festival,
                                  onTap: () => go(
                                    context,
                                    MyRoutes.notificationsRoute,
                                  ),
                                ),
                              ),
                              menuItem(
                                icon: Icons.person_outline,
                                title: "My Profile",
                                festival: festival,
                                onTap: () => go(context, MyRoutes.profileRoute),
                              ),
                              menuItem(
                                icon: Icons.settings_outlined,
                                title: "Settings",
                                festival: festival,
                                onTap: () =>
                                    go(context, MyRoutes.settingsRoute),
                              ),
                              sectionLabel("MORE", festival),
                              menuItem(
                                icon: Icons.help_outline,
                                title: "Help & Support",
                                festival: festival,
                                onTap: () => go(context, MyRoutes.helpSupportRoute),
                              ),
                              menuItem(
                                icon: Icons.info_outline,
                                title: "About Us",
                                festival: festival,
                                onTap: () => go(context, MyRoutes.aboutUsRoute),
                              ),
                            ],
                          ),
                        ),

                        // ---------- Logout Button (festival-themed) ----------
                        SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                await ApiService.instance.logout();
                                CartStore.instance.clearCart();
                                NotificationStore.instance.reset();
                                try {
                                  await AuthService().signOut();
                                } catch (_) {}
                                if (!context.mounted) return;
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  MyRoutes.loginRoute,
                                  (route) => false,
                                );
                              },
                              child: Container(
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: festival.isFestival
                                      ? LinearGradient(
                                          colors: festival.bannerGradient,
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        )
                                      : null,
                                  color: festival.isFestival
                                      ? null
                                      : activeAccent,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: activeAccent.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.logout,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Logout",
                                      style: festival.uiTextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Small heading above a group of items.
  Widget sectionLabel(String text, FestivalThemeData festival) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
      child: Text(
        text,
        style: festival.uiTextStyle(
          color: festival.isFestival
              ? festival.primaryDark.withValues(alpha: 0.65)
              : greyText,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // One menu row styled dynamically with the active festival theme.
  Widget menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required FestivalThemeData festival,
    bool selected = false,
    int badge = 0,
  }) {
    final accent = festival.accent;
    final tileBg = festival.isFestival ? Colors.white : fieldGrey;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: selected && festival.isFestival
                  ? LinearGradient(
                      colors: festival.bannerGradient,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              color: selected
                  ? (festival.isFestival ? null : accent)
                  : tileBg,
              borderRadius: BorderRadius.circular(16),
              border: !selected && festival.isFestival
                  ? Border.all(
                      color: festival.cardBorderTint.withValues(alpha: 0.6),
                    )
                  : null,
            ),
            child: ListTile(
            onTap: onTap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            visualDensity: const VisualDensity(vertical: -1),
            leading: Icon(icon, color: selected ? Colors.white : accent),
            title: Text(
              title,
              style: festival.uiTextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: selected ? Colors.white : navy,
              ),
            ),
            trailing: badge > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.25)
                          : accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "$badge",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: selected ? Colors.white : greyText,
                  ),
          ),
        ),
      ),
    ),
    );
  }
}

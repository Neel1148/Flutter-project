import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_services.dart';
import 'package:flutter_application_1/utils/api_config.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/notification_store.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:google_fonts/google_fonts.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  // Same brand colors as the login page
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color sky = Color(0xFF38BDF8);
  static const Color greyText = Color(0xFF667085);
  static const Color fieldGrey = Color(0xFFF2F4F9); // same as login text fields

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
    return Drawer(
      backgroundColor: navy,
      child: Column(
        children: [
          // ---------- Banner (same style as the login banner) ----------
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 18,
              20,
              26,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [navy, Color(0xFF1D3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Glow circle + laptop icon, like the login illustration
                Positioned(
                  right: -10,
                  top: 0,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sky.withValues(alpha: 0.18),
                    ),
                    child: const Icon(
                      Icons.laptop_mac,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: blue,
                            borderRadius: BorderRadius.circular(10),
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
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            fontFamily: GoogleFonts.lato().fontFamily,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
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
                              decoration: const BoxDecoration(
                                color: sky,
                                shape: BoxShape.circle,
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
                                        child: const Icon(
                                          Icons.person,
                                          size: 38,
                                          color: blue,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              (user?['name'] as String?) ?? "Guest",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: GoogleFonts.lato().fontFamily,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              (user?['email'] as String?) ?? "",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          // ---------- White rounded sheet (same as the login form sheet) ----------
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                          sectionLabel("SHOP"),
                          menuItem(
                            icon: Icons.home_outlined,
                            title: "Home",
                            selected: true,
                            onTap: () => Navigator.pop(context),
                          ),
                          menuItem(
                            icon: Icons.inventory_2_outlined,
                            title: "My Orders",
                            onTap: () => go(context, MyRoutes.ordersRoute),
                          ),
                          // Rebuilds by itself when the cart changes (live badge).
                          ListenableBuilder(
                            listenable: CartStore.instance,
                            builder: (context, _) => menuItem(
                              icon: Icons.shopping_cart_outlined,
                              title: "My Cart",
                              badge: CartStore.instance.cartCount,
                              onTap: () => go(context, MyRoutes.cartRoute),
                            ),
                          ),
                          menuItem(
                            icon: Icons.favorite_border,
                            title: "My Wishlist",
                            onTap: () => soon(context, "My Wishlist"),
                          ),
                          menuItem(
                            icon: Icons.grid_view_outlined,
                            title: "Categories",
                            onTap: () => soon(context, "Categories"),
                          ),
                          sectionLabel("ACCOUNT"),
                          ListenableBuilder(
                            listenable: NotificationStore.instance,
                            builder: (context, _) => menuItem(
                              icon: Icons.notifications_none,
                              title: "Notifications",
                              badge: NotificationStore.instance.unreadCount,
                              onTap: () =>
                                  go(context, MyRoutes.notificationsRoute),
                            ),
                          ),
                          menuItem(
                            icon: Icons.person_outline,
                            title: "My Profile",
                            onTap: () => go(context, MyRoutes.profileRoute),
                          ),
                          menuItem(
                            icon: Icons.settings_outlined,
                            title: "Settings",
                            onTap: () => soon(context, "Settings"),
                          ),
                          sectionLabel("MORE"),
                          menuItem(
                            icon: Icons.help_outline,
                            title: "Help & Support",
                            onTap: () => soon(context, "Help & Support"),
                          ),
                          menuItem(
                            icon: Icons.info_outline,
                            title: "About Us",
                            onTap: () => soon(context, "About Us"),
                          ),
                        ],
                      ),
                    ),
                    // ---------- Logout (same button as Login) ----------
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
                              color: blue,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: blue.withValues(alpha: 0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.logout, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  "Logout",
                                  style: TextStyle(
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
  }

  // Small grey heading above a group of items.
  Widget sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
      child: Text(
        text,
        style: const TextStyle(
          color: greyText,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // One menu row styled like the login text fields (rounded grey box).
  // The selected row is blue like the login button.
  Widget menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool selected = false,
    int badge = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? blue : fieldGrey,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        visualDensity: const VisualDensity(vertical: -1),
        leading: Icon(icon, color: selected ? Colors.white : blue),
        title: Text(
          title,
          style: TextStyle(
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
                  color: blue,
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
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/data/product_data.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/notification_store.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/widgets/drawer.dart';
import 'package:flutter_application_1/widgets/festival_mascot.dart';
import 'package:flutter_application_1/widgets/home/category_strip.dart';
import 'package:flutter_application_1/widgets/home/featured_product_card.dart';
import 'package:flutter_application_1/widgets/home/filter_dropdown_row.dart';
import 'package:flutter_application_1/widgets/home/home_bottom_nav.dart';
import 'package:flutter_application_1/widgets/home/home_hero_section.dart';
import 'package:flutter_application_1/widgets/home/home_theme.dart';
import 'package:flutter_application_1/widgets/home/mega_sale_banner.dart';
import 'package:flutter_application_1/widgets/product_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Color get navy => HomeDesignTokens.darkText;
  Color get blue => HomeDesignTokens.primaryRed;
  Color get sky => HomeDesignTokens.purpleEnd;
  static const Color greyText = HomeDesignTokens.mutedText;
  Color get pageBg => HomeDesignTokens.pageBackground;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tab = 0; // 0 = Home, 1 = Categories, 2 = Wishlist
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _offersKey = GlobalKey();
  final _mascotController = FestivalMascotController();
  String _query = "";
  String? _selectedCategory;

  final Set<int> _wishlist = {}; // product ids
  final Set<int> _saving = {}; // wishlist requests in progress
  String _sort = "Relevance";
  String _brand = "All Brands";
  List<int> _recent = []; // product ids, newest first
  static const _recentKey = "technova_recently_viewed";

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_recentKey) ?? const [];
    if (!mounted) return;
    setState(() => _recent = saved.map(int.tryParse).nonNulls.toList());
  }

  Future<void> _rememberViewed(int id) async {
    setState(
      () => _recent = [id, ..._recent.where((e) => e != id)].take(8).toList(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey, [for (final e in _recent) "$e"]);
  }

  List<Product> get recentProducts => [
    for (final id in _recent) ...ProductData.products.where((p) => p.id == id),
  ];

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    CartStore.instance.reset(); // drop a previous user's cart
    CartStore.instance.addListener(_refresh);
    CartStore.instance.syncError.addListener(_showSyncError);
    CartStore.instance.loadFromServer();
    NotificationStore.instance.reset();
    NotificationStore.instance.loadFromServer();
    _loadProducts();
    _loadWishlist();
    _loadRecent();
  }

  Future<void> _loadProducts() async {
    try {
      final items = await ApiService.instance.fetchDummyJsonProducts();
      if (!mounted || items.isEmpty) return;
      ProductData.setProducts(items);
      setState(() {
        if (_selectedCategory != null &&
            !ProductData.categories.any((c) => c.name == _selectedCategory)) {
          _selectedCategory = null;
        }
        if (_brand != "All Brands" &&
            !ProductData.products.any((p) => p.brand == _brand)) {
          _brand = "All Brands";
        }
      });
    } catch (_) {
      // Keep built-in fallback products if offline.
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _showSyncError() {
    final message = CartStore.instance.syncError.value;
    if (message != null) _showMessage(message);
  }

  Future<void> _loadWishlist() async {
    if (!ApiService.instance.isLoggedIn) return;
    try {
      final ids = await ApiService.instance.getWishlistIds();
      if (mounted) {
        setState(
          () => _wishlist
            ..clear()
            ..addAll(ids),
        );
      }
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage("Couldn't load your wishlist.");
    }
  }

  @override
  void dispose() {
    CartStore.instance.removeListener(_refresh);
    CartStore.instance.syncError.removeListener(_showSyncError);
    _searchController.dispose();
    _scrollController.dispose();
    _mascotController.dispose();
    super.dispose();
  }

  void _scrollToSpecialOffers() {
    final ctx = _offersKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    } else {
      setState(() => _tab = 1);
    }
  }

  // ---------------- Cart / wishlist helpers ----------------
  // The cart lives in CartStore so the Cart and Orders pages can share it.
  int get cartCount => CartStore.instance.cartCount;

  void openCart() => Navigator.pushNamed(context, MyRoutes.cartRoute);

  void addToCart(Product p, {int qty = 1}) {
    CartStore.instance.addToCart(p, qty: qty);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text("${p.name} added to cart"),
          action: SnackBarAction(
            label: "VIEW CART",
            textColor: sky,
            onPressed: openCart,
          ),
        ),
      );
  }

  Future<void> toggleWishlist(Product p) async {
    if (!_saving.add(p.id)) return;
    final wasLiked = _wishlist.contains(p.id);
    void apply(bool liked) =>
        setState(() => liked ? _wishlist.add(p.id) : _wishlist.remove(p.id));
    apply(!wasLiked); // update the heart immediately
    try {
      if (ApiService.instance.isLoggedIn) {
        final liked = await ApiService.instance.toggleWishlist(p.id, product: p);
        if (mounted) apply(liked);
      }
    } on ApiException catch (e) {
      if (mounted) apply(wasLiked);
      _showMessage(e.message);
    } catch (_) {
      if (mounted) apply(wasLiked);
      _showMessage("Couldn't update your wishlist.");
    } finally {
      _saving.remove(p.id);
    }
  }

  // ---------------- Build ----------------
  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      key: _scaffoldKey,
      backgroundColor: pageBg,
      drawer: const MyDrawer(),
      appBar: _tab == 0
          ? null
          : AppBar(
              backgroundColor: HomeDesignTokens.darkGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              title: Text(
                _tab == 1 ? "Categories" : "Wishlist",
                style: HomeDesignTokens.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: "Cart",
                  onPressed: openCart,
                  icon: Badge(
                    isLabelVisible: cartCount > 0,
                    backgroundColor: HomeDesignTokens.primaryRed,
                    label: Text("$cartCount"),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                ),
              ],
            ),
      body: IndexedStack(
        index: _tab,
        children: [homeTab(), categoriesTab(), wishlistTab()],
      ),
      bottomNavigationBar: HomeBottomNav(
        currentIndex: _tab,
        onTap: (index) {
          if (index == 3) {
            Navigator.pushNamed(context, MyRoutes.profileRoute);
          } else {
            setState(() => _tab = index);
          }
        },
      ),
    );

    return ColoredBox(
      color: pageBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double designWidth = 390.0;
          const double designHeight = 844.0;
          final bool isWide = constraints.maxWidth > 430;

          if (isWide) {
            return Container(
              color: Colors.black,
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: designWidth,
                  height: designHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: scaffold,
                  ),
                ),
              ),
            );
          }

          final double scaledHeight =
              constraints.maxHeight * (designWidth / constraints.maxWidth);
          return FittedBox(
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: designWidth,
              height: scaledHeight,
              child: scaffold,
            ),
          );
        },
      ),
    );
  }

  // ---------------- Home tab ----------------
  List<Product> get filteredProducts {
    final q = _query.trim().toLowerCase();
    final list = ProductData.products.where((p) {
      if (_brand != "All Brands" && p.brand != _brand) return false;
      final categoryOk =
          _selectedCategory == null ||
          ProductData.matchesCategory(p, _selectedCategory!);
      final searchOk =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return categoryOk && searchOk;
    }).toList();
    if (_sort == "Price: low to high") {
      list.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
    } else if (_sort == "Price: high to low") {
      list.sort((a, b) => b.discountedPrice.compareTo(a.discountedPrice));
    } else if (_sort == "Top rated") {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  Widget sortFilterBar() {
    final brands = ProductData.products.map((p) => p.brand).toSet().toList()
      ..sort();
    final brandOptions = ["All Brands", ...brands];
    final selectedBrand = brandOptions.contains(_brand) ? _brand : "All Brands";
    return FilterDropdownRow(
      selectedBrand: selectedBrand,
      brandOptions: brandOptions,
      onBrandChanged: (v) => setState(() => _brand = v),
      selectedSort: _sort,
      sortOptions: const [
        "Relevance",
        "Price: low to high",
        "Price: high to low",
        "Top rated",
      ],
      onSortChanged: (v) => setState(() => _sort = v),
    );
  }

  Widget homeTab() {
    final isFiltering =
        _query.trim().isNotEmpty ||
        _selectedCategory != null ||
        _sort != "Relevance" ||
        _brand != "All Brands";

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ListenableBuilder(
          listenable: NotificationStore.instance,
          builder: (context, _) {
            final unread = NotificationStore.instance.unreadCount;
            final notifBadge = unread > 0
                ? unread
                : (!ApiService.instance.isLoggedIn ? 3 : 0);
            final cartBadge = cartCount > 0
                ? cartCount
                : (!ApiService.instance.isLoggedIn ? 2 : 0);

            return HomeHeroSection(
              searchController: _searchController,
              query: _query,
              onSearchChanged: (value) => setState(() => _query = value),
              onClearSearch: () {
                _searchController.clear();
                setState(() => _query = "");
              },
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onNotificationsTap: () =>
                  Navigator.pushNamed(context, MyRoutes.notificationsRoute),
              onWishlistTap: () => setState(() => _tab = 2),
              onCartTap: openCart,
              onShopNowTap: _scrollToSpecialOffers,
              notificationCount: notifBadge,
              cartCount: cartBadge,
            );
          },
        ),
        if (!isFiltering)
          MegaSaleBanner(
            onShopNow: () => setState(() => _tab = 1),
          ),
        CategoryStrip(
          categories: ProductData.categories,
          selectedCategory: _selectedCategory,
          onSelectCategory: (cat) => setState(() => _selectedCategory = cat),
          onViewAll: () => setState(() => _tab = 1),
        ),
        sortFilterBar(),
        if (isFiltering) ...[
          sectionHeader(
            "${filteredProducts.length} product(s)"
            "${_selectedCategory != null ? ' in $_selectedCategory' : ''}",
          ),
          if (filteredProducts.isEmpty)
            emptyMessage(
              Icons.search_off,
              "No products found",
              "Try a different name, brand or category.",
            )
          else
            productGrid(filteredProducts),
        ] else ...[
          Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "🎁 Featured Products",
                            style: HomeDesignTokens.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: HomeDesignTokens.darkText,
                            ),
                          ),
                        ),
                        Opacity(
                          opacity: 0.35,
                          child: Image.asset(
                            'assets/images/snowflake.png',
                            width: 18,
                            height: 18,
                            errorBuilder: (c, e, s) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  productGrid(ProductData.featured.take(2).toList()),
                ],
              ),
            ],
          ),
          Container(
            key: _offersKey,
            child: sectionHeader(
              "Special Offers",
              chip: "Up to 40% OFF",
            ),
          ),
          productRow(ProductData.specialOffers),
          if (recentProducts.isNotEmpty) ...[
            sectionHeader("Recently Viewed"),
            productRow(recentProducts),
          ],
          sectionHeader("Best Selling"),
          productGrid(ProductData.bestSellers),
        ],
      ],
    );
  }

  Widget promoBanner(List<dynamic> data) {
    final theme = FestivalThemeManager.instance.currentTheme;
    final colors = List<Color>.from(data[3]);
    final chipLabel = data.length > 4 ? data[4] as String? : null;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: theme.isFestival
            ? Border.all(
                color: theme.secondaryAccent.withValues(alpha: 0.35),
                width: 1.1,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.24),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (theme.isFestival) ...[
            Positioned(
              right: 88,
              top: -2,
              child: Icon(
                theme.icon,
                size: 16,
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            Positioned(
              left: 150,
              bottom: 0,
              child: Icon(
                Icons.auto_awesome,
                size: 14,
                color: theme.secondaryAccent.withValues(alpha: 0.45),
              ),
            ),
          ],
          Row(
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (chipLabel != null && chipLabel.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.secondaryAccent.withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          chipLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.uiTextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                    Text(
                      data[0] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.uiTextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data[1] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.uiTextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _tab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Shop Now",
                              style: theme.uiTextStyle(
                                color: colors.first,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: colors.first,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                    Icon(
                      data[2] as IconData,
                      size: 46,
                      color: Colors.white.withValues(alpha: 0.94),
                    ),
                    if (theme.isFestival)
                      Positioned(
                        right: 2,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: colors.first.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.secondaryAccent,
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.card_giftcard_rounded,
                            size: 16,
                            color: theme.secondaryAccent,
                          ),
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
  }

  Widget sectionHeader(
    String title, {
    String? chip,
    IconData? icon,
    VoidCallback? onViewAll,
  }) {
    final theme = FestivalThemeManager.instance.currentTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: blue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 17, color: blue),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: theme.uiTextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: navy,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                if (chip != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      chip,
                      style: theme.uiTextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onViewAll != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onViewAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "View All",
                    style: theme.uiTextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: navy,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: navy),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget categoryChip(ProductCategory c) {
    final selected = _selectedCategory == c.name;
    final theme = FestivalThemeManager.instance.currentTheme;
    final isFestive = theme.isFestival;

    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = selected ? null : c.name;
      }),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [blue, Color.lerp(blue, sky, 0.35) ?? blue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [
                          c.color.withValues(alpha: isFestive ? 0.17 : 0.13),
                          isFestive
                              ? theme.secondaryAccent.withValues(alpha: 0.10)
                              : c.color.withValues(alpha: 0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? blue
                      : (isFestive
                            ? theme.cardBorderTint
                            : c.color.withValues(alpha: 0.18)),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (selected ? blue : c.color).withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      c.icon,
                      color: selected ? Colors.white : c.color,
                      size: 28,
                    ),
                  ),
                  if (isFestive)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Icon(
                        theme.icon,
                        size: 10.5,
                        color: selected
                            ? Colors.white.withValues(alpha: 0.85)
                            : theme.accent.withValues(alpha: 0.55),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              c.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: theme.uiTextStyle(
                fontSize: 11.5,
                height: 1.15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? blue : navy,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyMessage(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: blue.withValues(alpha: 0.1),
            ),
            child: Icon(icon, size: 52, color: blue),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: greyText),
          ),
        ],
      ),
    );
  }

  // ---------------- Categories tab ----------------
  Widget categoriesTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ProductData.categories.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, i) {
        final c = ProductData.categories[i];
        final count = ProductData.byCategory(c.name).length;
        final theme = FestivalThemeManager.instance.currentTheme;
        return GestureDetector(
          onTap: () => setState(() {
            _selectedCategory = c.name;
            _tab = 0; // jump to Home with the filter applied
          }),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: theme.isFestival
                  ? Border.all(color: theme.cardBorderTint, width: 1.2)
                  : null,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14101828),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        c.color.withValues(alpha: 0.16),
                        theme.isFestival
                            ? theme.secondaryAccent.withValues(alpha: 0.10)
                            : c.color.withValues(alpha: 0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(c.icon, color: c.color, size: 30),
                ),
                const SizedBox(height: 10),
                Text(
                  c.name,
                  style: theme.uiTextStyle(
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
                Text(
                  "$count products",
                  style: theme.uiTextStyle(fontSize: 12, color: greyText),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- Wishlist tab ----------------
  Widget wishlistTab() {
    final items = ProductData.products
        .where((p) => _wishlist.contains(p.id))
        .toList();
    if (items.isEmpty) {
      return Center(
        child: emptyMessage(
          Icons.favorite_border,
          "Your wishlist is empty",
          "Tap the heart on any product to save it here.",
        ),
      );
    }
    return ListView(children: [productGrid(items)]);
  }

  // ---------------- Product widgets ----------------
  Widget productRow(List<Product> products) {
    return SizedBox(
      height: 214,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: products.length,
        separatorBuilder: (context, i) => const SizedBox(width: 12),
        itemBuilder: (context, i) =>
            SizedBox(width: 166, child: productCard(products[i])),
      ),
    );
  }

  Widget productGrid(List<Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.90,
      ),
      itemBuilder: (context, i) => productCard(products[i]),
    );
  }

  // Image from bundled assets or the internet with a loader and fallback.
  Widget productImage(String url, {int? productId, BoxFit fit = BoxFit.cover}) {
    return ProductImage(url: url, productId: productId, fit: fit, iconSize: 48);
  }

  Widget productCard(Product p) {
    return FeaturedProductCard(
      product: p,
      isWishlisted: _wishlist.contains(p.id),
      onTap: () {
        if (p.hasDiscount) {
          _mascotController.trigger(MascotState.celebrate);
        }
        showProduct(p);
      },
      onToggleWishlist: () => toggleWishlist(p),
    );
  }

  // ---------------- Product details bottom sheet ----------------
  void showProduct(Product p) {
    _rememberViewed(p.id);
    int qty = 1;
    int colorIndex = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.88,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD0D5DD),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: productImage(p.imageUrl, productId: p.id),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    p.category.toUpperCase(),
                    style: TextStyle(
                      color: blue,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E9E6B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${p.rating}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "${p.reviews} ratings & reviews",
                        style: const TextStyle(color: greyText, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(
                        formatPrice(p.discountedPrice),
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: blue,
                        ),
                      ),
                      if (p.hasDiscount) ...[
                        Text(
                          formatPrice(p.price),
                          style: const TextStyle(
                            fontSize: 15,
                            color: greyText,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        Text(
                          "${p.discountPercent}% OFF",
                          style: const TextStyle(
                            color: Color(0xFF2E9E6B),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    p.description,
                    style: const TextStyle(
                      color: greyText,
                      height: 1.6,
                      fontSize: 14,
                    ),
                  ),
                  if (p.colors.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      "Color: ${p.colors[colorIndex].name}",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(p.colors.length, (i) {
                        final selected = i == colorIndex;
                        return GestureDetector(
                          onTap: () => setSheet(() => colorIndex = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? blue : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: p.colors[i].color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFD0D5DD),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        "Quantity",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: navy,
                        ),
                      ),
                      const Spacer(),
                      qtyControl(
                        qty,
                        onMinus: () {
                          if (qty > 1) setSheet(() => qty--);
                        },
                        onPlus: () => setSheet(() => qty++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            addToCart(p, qty: qty);
                          },
                          child: Container(
                            height: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: blue, width: 1.5),
                            ),
                            child: Text(
                              "Add to Cart",
                              style: TextStyle(
                                color: blue,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            CartStore.instance.addToCart(p, qty: qty);
                            openCart();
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
                            child: const Text(
                              "Buy Now",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget qtyControl(
    int qty, {
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    Widget button(IconData icon, VoidCallback onTap) => InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(icon, size: 18, color: blue),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove, onMinus),
          SizedBox(
            width: 34,
            child: Text(
              "$qty",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          button(Icons.add, onPlus),
        ],
      ),
    );
  }
}

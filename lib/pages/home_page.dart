// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/data/product_data.dart';
// import 'package:flutter_application_1/models/product.dart';
// import 'package:flutter_application_1/utils/cart_store.dart';
// import 'package:flutter_application_1/utils/routes.dart';
// import 'package:flutter_application_1/services/api_service.dart';
// import 'package:flutter_application_1/widgets/drawer.dart';
// import 'package:google_fonts/google_fonts.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   // Same brand colors as the login page and drawer
//   static const Color navy = Color(0xFF101828);
//   static const Color blue = Color(0xFF2563EB);
//   static const Color sky = Color(0xFF38BDF8);
//   static const Color greyText = Color(0xFF667085);
//   static const Color pageBg = Color(0xFFF5F7FB);

//   int _tab = 0; // 0 = Home, 1 = Categories, 2 = Wishlist
//   final _searchController = TextEditingController();
//   final _bannerController = PageController(viewportFraction: 0.92);
//   String _query = "";
//   String? _selectedCategory;
//   int _bannerIndex = 0;

//   final Set<int> _wishlist = {}; // product ids
//   final Set<int> _saving = {}; // wishlist requests in progress
//   String _sort = "Relevance";
//   String _brand = "All brands";

//   // Promotional banners: title, subtitle, icon, gradient colors
//   final List<List<dynamic>> _banners = const [
//     [
//       "Mega Electronics Sale",
//       "Up to 40% off on top gadgets",
//       Icons.devices,
//       [Color(0xFF2563EB), Color(0xFF38BDF8)],
//     ],
//     [
//       "New Flagship Phones",
//       "iPhone 16 Pro, Galaxy S25 & more",
//       Icons.smartphone,
//       [Color(0xFF101828), Color(0xFF2563EB)],
//     ],
//     [
//       "Level Up Your Gaming",
//       "Laptops, controllers & accessories",
//       Icons.sports_esports,
//       [Color(0xFF7C5CFF), Color(0xFF2563EB)],
//     ],
//   ];

//   void _refresh() {
//     if (mounted) setState(() {});
//   }

//   @override
//   void initState() {
//     super.initState();
//     CartStore.instance.reset(); // drop a previous user's cart
//     CartStore.instance.addListener(_refresh);
//     CartStore.instance.syncError.addListener(_showSyncError);
//     CartStore.instance.loadFromServer();
//     _loadWishlist();
//   }

//   void _showMessage(String text) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
//   }

//   void _showSyncError() {
//     final message = CartStore.instance.syncError.value;
//     if (message != null) _showMessage(message);
//   }

//   Future<void> _loadWishlist() async {
//     if (!ApiService.instance.isLoggedIn) return;
//     try {
//       final ids = await ApiService.instance.getWishlistIds();
//       if (mounted) setState(() => _wishlist..clear()..addAll(ids));
//     } catch (_) {
//       _showMessage("Couldn't load your wishlist.");
//     }
//   }

//   @override
//   void dispose() {
//     CartStore.instance.removeListener(_refresh);
//     CartStore.instance.syncError.removeListener(_showSyncError);
//     _searchController.dispose();
//     _bannerController.dispose();
//     super.dispose();
//   }

//   // ---------------- Cart / wishlist helpers ----------------
//   // The cart lives in CartStore so the Cart and Orders pages can share it.
//   int get cartCount => CartStore.instance.cartCount;

//   void openCart() => Navigator.pushNamed(context, MyRoutes.cartRoute);

//   void addToCart(Product p, {int qty = 1}) {
//     CartStore.instance.addToCart(p, qty: qty);
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Text("${p.name} added to cart"),
//           action: SnackBarAction(
//             label: "VIEW CART",
//             textColor: sky,
//             onPressed: openCart,
//           ),
//         ),
//       );
//   }

//   Future<void> toggleWishlist(Product p) async {
//     if (!_saving.add(p.id)) return;
//     final wasLiked = _wishlist.contains(p.id);
//     void apply(bool liked) => setState(
//       () => liked ? _wishlist.add(p.id) : _wishlist.remove(p.id),
//     );
//     apply(!wasLiked); // update the heart immediately
//     try {
//       if (ApiService.instance.isLoggedIn) {
//         final liked = await ApiService.instance.toggleWishlist(p.id);
//         if (mounted) apply(liked);
//       }
//     } catch (_) {
//       if (mounted) apply(wasLiked);
//       _showMessage("Couldn't update your wishlist.");
//     } finally {
//       _saving.remove(p.id);
//     }
//   }

//   // ---------------- Build ----------------
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: pageBg,
//       drawer: const MyDrawer(),
//       appBar: AppBar(
//         backgroundColor: navy,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         title: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(5),
//               decoration: BoxDecoration(
//                 color: blue,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(Icons.bolt, size: 20, color: Colors.white),
//             ),
//             const SizedBox(width: 8),
//             Text(
//               "TechNova",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 22,
//                 fontFamily: GoogleFonts.lato().fontFamily,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           IconButton(
//             tooltip: "Wishlist",
//             onPressed: () => setState(() => _tab = 2),
//             icon: Badge(
//               isLabelVisible: _wishlist.isNotEmpty,
//               label: Text("${_wishlist.length}"),
//               child: const Icon(Icons.favorite_border),
//             ),
//           ),
//           IconButton(
//             tooltip: "Cart",
//             onPressed: openCart,
//             icon: Badge(
//               isLabelVisible: cartCount > 0,
//               label: Text("$cartCount"),
//               child: const Icon(Icons.shopping_cart_outlined),
//             ),
//           ),
//           const SizedBox(width: 4),
//         ],
//       ),
//       body: IndexedStack(
//         index: _tab,
//         children: [homeTab(), categoriesTab(), wishlistTab()],
//       ),
//       bottomNavigationBar: NavigationBar(
//         backgroundColor: Colors.white,
//         indicatorColor: blue.withValues(alpha: 0.12),
//         selectedIndex: _tab,
//         onDestinationSelected: (index) {
//           if (index == 3) {
//             // Profile opens as its own page.
//             Navigator.pushNamed(context, MyRoutes.profileRoute);
//           } else {
//             setState(() => _tab = index);
//           }
//         },
//         destinations: const [
//           NavigationDestination(
//             icon: Icon(Icons.home_outlined),
//             selectedIcon: Icon(Icons.home, color: blue),
//             label: "Home",
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.grid_view_outlined),
//             selectedIcon: Icon(Icons.grid_view_rounded, color: blue),
//             label: "Categories",
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.favorite_border),
//             selectedIcon: Icon(Icons.favorite, color: blue),
//             label: "Wishlist",
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.person_outline),
//             selectedIcon: Icon(Icons.person, color: blue),
//             label: "Profile",
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------- Home tab ----------------
//   List<Product> get filteredProducts {
//     final q = _query.trim().toLowerCase();
//     final list = ProductData.products.where((p) {
//       if (_brand != "All brands" && p.brand != _brand) return false;
//       final categoryOk =
//           _selectedCategory == null || p.category == _selectedCategory;
//       final searchOk =
//           q.isEmpty ||
//           p.name.toLowerCase().contains(q) ||
//           p.brand.toLowerCase().contains(q) ||
//           p.category.toLowerCase().contains(q);
//       return categoryOk && searchOk;
//     }).toList();
//     if (_sort == "Price: low to high") {
//       list.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
//     } else if (_sort == "Price: high to low") {
//       list.sort((a, b) => b.discountedPrice.compareTo(a.discountedPrice));
//     } else if (_sort == "Top rated") {
//       list.sort((a, b) => b.rating.compareTo(a.rating));
//     }
//     return list;
//   }

//   Widget sortFilterBar() {
//     Widget menu(String value, List<String> options, ValueChanged<String> pick) =>
//         Expanded(
//           child: DropdownButton<String>(
//             value: value,
//             isExpanded: true,
//             items: [
//               for (final o in options)
//                 DropdownMenuItem(value: o, child: Text(o)),
//             ],
//             onChanged: (v) => setState(() => pick(v!)),
//           ),
//         );
//     final brands = ProductData.products.map((p) => p.brand).toSet().toList()
//       ..sort();
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
//       child: Row(
//         children: [
//           menu(_sort, const [
//             "Relevance",
//             "Price: low to high",
//             "Price: high to low",
//             "Top rated",
//           ], (v) => _sort = v),
//           const SizedBox(width: 16),
//           menu(_brand, ["All brands", ...brands], (v) => _brand = v),
//         ],
//       ),
//     );
//   }

//   Widget homeTab() {
//     final isFiltering =
//         _query.trim().isNotEmpty ||
//         _selectedCategory != null ||
//         _sort != "Relevance" ||
//         _brand != "All brands";

//     return ListView(
//       padding: const EdgeInsets.only(bottom: 24),
//       children: [
//         // Navy header with the search bar
//         Container(
//           padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
//           decoration: const BoxDecoration(
//             color: navy,
//             borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
//           ),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: TextField(
//               controller: _searchController,
//               onChanged: (value) => setState(() => _query = value),
//               textInputAction: TextInputAction.search,
//               decoration: InputDecoration(
//                 hintText: "Search phones, laptops, headphones...",
//                 hintStyle: const TextStyle(color: greyText, fontSize: 14),
//                 prefixIcon: const Icon(Icons.search, color: greyText),
//                 suffixIcon: _query.isEmpty
//                     ? null
//                     : IconButton(
//                         icon: const Icon(Icons.close, color: greyText),
//                         onPressed: () {
//                           _searchController.clear();
//                           setState(() => _query = "");
//                         },
//                       ),
//                 border: InputBorder.none,
//                 contentPadding: const EdgeInsets.symmetric(vertical: 16),
//               ),
//             ),
//           ),
//         ),
//         if (!isFiltering) ...[
//           const SizedBox(height: 16),
//           // Promotional banners
//           SizedBox(
//             height: 160,
//             child: PageView.builder(
//               controller: _bannerController,
//               itemCount: _banners.length,
//               onPageChanged: (i) => setState(() => _bannerIndex = i),
//               itemBuilder: (context, i) => promoBanner(_banners[i]),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: List.generate(_banners.length, (i) {
//               final active = i == _bannerIndex;
//               return AnimatedContainer(
//                 duration: const Duration(milliseconds: 250),
//                 margin: const EdgeInsets.symmetric(horizontal: 3),
//                 width: active ? 22 : 7,
//                 height: 7,
//                 decoration: BoxDecoration(
//                   color: active ? blue : const Color(0xFFD0D5DD),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//               );
//             }),
//           ),
//         ],
//         sectionHeader("Categories"),
//         SizedBox(
//           height: 100,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             itemCount: ProductData.categories.length,
//             separatorBuilder: (context, i) => const SizedBox(width: 10),
//             itemBuilder: (context, i) =>
//                 categoryChip(ProductData.categories[i]),
//           ),
//         ),
//         sortFilterBar(),
//         if (isFiltering) ...[
//           sectionHeader(
//             "${filteredProducts.length} product(s)"
//             "${_selectedCategory != null ? ' in $_selectedCategory' : ''}",
//           ),
//           if (filteredProducts.isEmpty)
//             emptyMessage(
//               Icons.search_off,
//               "No products found",
//               "Try a different name, brand or category.",
//             )
//           else
//             productGrid(filteredProducts),
//         ] else ...[
//           sectionHeader("Featured Products"),
//           productRow(ProductData.featured),
//           sectionHeader("Special Offers", chip: "Up to 40% OFF"),
//           productRow(ProductData.specialOffers),
//           sectionHeader("Best Selling"),
//           productGrid(ProductData.bestSellers),
//         ],
//       ],
//     );
//   }

//   Widget promoBanner(List<dynamic> data) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 4),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: List<Color>.from(data[3]),
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(24),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   data[0] as String,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   data[1] as String,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: Colors.white.withValues(alpha: 0.85),
//                     fontSize: 12,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 InkWell(
//                   borderRadius: BorderRadius.circular(12),
//                   onTap: () => setState(() => _tab = 1),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 18,
//                       vertical: 9,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       "Shop Now",
//                       style: TextStyle(
//                         color: navy,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Icon(
//             data[2] as IconData,
//             size: 80,
//             color: Colors.white.withValues(alpha: 0.9),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget sectionHeader(String title, {String? chip}) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
//       child: Row(
//         children: [
//           Flexible(
//             child: Text(
//               title,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 color: navy,
//               ),
//             ),
//           ),
//           if (chip != null) ...[
//             const SizedBox(width: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE5484D),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Text(
//                 chip,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 11,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget categoryChip(ProductCategory c) {
//     final selected = _selectedCategory == c.name;
//     return GestureDetector(
//       onTap: () => setState(() {
//         _selectedCategory = selected ? null : c.name;
//       }),
//       child: SizedBox(
//         width: 78,
//         child: Column(
//           children: [
//             AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               width: 62,
//               height: 62,
//               decoration: BoxDecoration(
//                 color: selected ? blue : c.color.withValues(alpha: 0.12),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Icon(
//                 c.icon,
//                 color: selected ? Colors.white : c.color,
//                 size: 28,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               c.name,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//                 color: selected ? blue : navy,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget emptyMessage(IconData icon, String title, String subtitle) {
//     return Padding(
//       padding: const EdgeInsets.all(40),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(22),
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: blue.withValues(alpha: 0.1),
//             ),
//             child: Icon(icon, size: 52, color: blue),
//           ),
//           const SizedBox(height: 18),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//               color: navy,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             subtitle,
//             textAlign: TextAlign.center,
//             style: const TextStyle(color: greyText),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------- Categories tab ----------------
//   Widget categoriesTab() {
//     return GridView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: ProductData.categories.length,
//       gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
//         maxCrossAxisExtent: 220,
//         mainAxisSpacing: 14,
//         crossAxisSpacing: 14,
//         childAspectRatio: 1.05,
//       ),
//       itemBuilder: (context, i) {
//         final c = ProductData.categories[i];
//         final count = ProductData.byCategory(c.name).length;
//         return GestureDetector(
//           onTap: () => setState(() {
//             _selectedCategory = c.name;
//             _tab = 0; // jump to Home with the filter applied
//           }),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(22),
//               boxShadow: const [
//                 BoxShadow(
//                   color: Color(0x14101828),
//                   blurRadius: 12,
//                   offset: Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   width: 58,
//                   height: 58,
//                   decoration: BoxDecoration(
//                     color: c.color.withValues(alpha: 0.12),
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                   child: Icon(c.icon, color: c.color, size: 30),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   c.name,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w700,
//                     color: navy,
//                   ),
//                 ),
//                 Text(
//                   "$count products",
//                   style: const TextStyle(fontSize: 12, color: greyText),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // ---------------- Wishlist tab ----------------
//   Widget wishlistTab() {
//     final items = ProductData.products
//         .where((p) => _wishlist.contains(p.id))
//         .toList();
//     if (items.isEmpty) {
//       return Center(
//         child: emptyMessage(
//           Icons.favorite_border,
//           "Your wishlist is empty",
//           "Tap the heart on any product to save it here.",
//         ),
//       );
//     }
//     return ListView(children: [productGrid(items)]);
//   }

//   // ---------------- Product widgets ----------------
//   Widget productRow(List<Product> products) {
//     return SizedBox(
//       height: 300,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//         itemCount: products.length,
//         separatorBuilder: (context, i) => const SizedBox(width: 12),
//         itemBuilder: (context, i) =>
//             SizedBox(width: 172, child: productCard(products[i])),
//       ),
//     );
//   }

//   Widget productGrid(List<Product> products) {
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       itemCount: products.length,
//       gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
//         maxCrossAxisExtent: 220,
//         mainAxisSpacing: 12,
//         crossAxisSpacing: 12,
//         childAspectRatio: 0.58,
//       ),
//       itemBuilder: (context, i) => productCard(products[i]),
//     );
//   }

//   // Image from the internet with a loader and an icon fallback.
//   Widget productImage(String url, {BoxFit fit = BoxFit.cover}) {
//     return Container(
//       color: const Color(0xFFEAF1FF),
//       child: Image.network(
//         url,
//         fit: fit,
//         width: double.infinity,
//         height: double.infinity,
//         loadingBuilder: (context, child, progress) {
//           if (progress == null) return child;
//           return const Center(
//             child: SizedBox(
//               width: 24,
//               height: 24,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//           );
//         },
//         errorBuilder: (context, error, stack) =>
//             const Center(child: Icon(Icons.devices, size: 48, color: blue)),
//       ),
//     );
//   }

//   Widget productCard(Product p) {
//     final liked = _wishlist.contains(p.id);
//     return GestureDetector(
//       onTap: () => showProduct(p),
//       child: Container(
//         clipBehavior: Clip.antiAlias,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: const [
//             BoxShadow(
//               color: Color(0x14101828),
//               blurRadius: 12,
//               offset: Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: Stack(
//                 children: [
//                   Positioned.fill(child: productImage(p.imageUrl)),
//                   if (p.hasDiscount)
//                     Positioned(
//                       top: 10,
//                       left: 10,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 3,
//                         ),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFE5484D),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           "${p.discountPercent}% OFF",
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 10,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ),
//                   Positioned(
//                     top: 6,
//                     right: 6,
//                     child: GestureDetector(
//                       onTap: () => toggleWishlist(p),
//                       child: Container(
//                         padding: const EdgeInsets.all(6),
//                         decoration: const BoxDecoration(
//                           color: Colors.white,
//                           shape: BoxShape.circle,
//                         ),
//                         child: AnimatedSwitcher(
//                           duration: const Duration(milliseconds: 250),
//                           transitionBuilder: (child, anim) =>
//                               ScaleTransition(scale: anim, child: child),
//                           child: Icon(
//                             liked ? Icons.favorite : Icons.favorite_border,
//                             key: ValueKey(liked),
//                             size: 18,
//                             color: liked ? const Color(0xFFE5484D) : greyText,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(10),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     p.name,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: navy,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Row(
//                     children: [
//                       const Icon(
//                         Icons.star_rounded,
//                         size: 16,
//                         color: Color(0xFFF59E0B),
//                       ),
//                       const SizedBox(width: 2),
//                       Text(
//                         "${p.rating}",
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       Flexible(
//                         child: Text(
//                           " (${p.reviews})",
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(fontSize: 11, color: greyText),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 4),
//                   Row(
//                     children: [
//                       Text(
//                         formatPrice(p.discountedPrice),
//                         style: const TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: blue,
//                         ),
//                       ),
//                       if (p.hasDiscount) ...[
//                         const SizedBox(width: 6),
//                         Flexible(
//                           child: Text(
//                             formatPrice(p.price),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(
//                               fontSize: 11,
//                               color: greyText,
//                               decoration: TextDecoration.lineThrough,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   InkWell(
//                     borderRadius: BorderRadius.circular(12),
//                     onTap: () => addToCart(p),
//                     child: Container(
//                       height: 34,
//                       alignment: Alignment.center,
//                       decoration: BoxDecoration(
//                         color: blue,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.add_shopping_cart,
//                             size: 15,
//                             color: Colors.white,
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             "Add to Cart",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ---------------- Product details bottom sheet ----------------
//   void showProduct(Product p) {
//     int qty = 1;
//     int colorIndex = 0;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//       ),
//       builder: (sheetContext) => StatefulBuilder(
//         builder: (sheetContext, setSheet) {
//           return ConstrainedBox(
//             constraints: BoxConstraints(
//               maxHeight: MediaQuery.of(context).size.height * 0.88,
//             ),
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Center(
//                     child: Container(
//                       width: 44,
//                       height: 5,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFD0D5DD),
//                         borderRadius: BorderRadius.circular(3),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(24),
//                     child: SizedBox(
//                       height: 220,
//                       width: double.infinity,
//                       child: productImage(p.imageUrl),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     p.category.toUpperCase(),
//                     style: const TextStyle(
//                       color: blue,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 12,
//                       letterSpacing: 1,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     p.name,
//                     style: const TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.w700,
//                       color: navy,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 3,
//                         ),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFF2E9E6B),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text(
//                               "${p.rating}",
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w700,
//                                 fontSize: 12,
//                               ),
//                             ),
//                             const Icon(
//                               Icons.star_rounded,
//                               size: 14,
//                               color: Colors.white,
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Text(
//                         "${p.reviews} ratings & reviews",
//                         style: const TextStyle(color: greyText, fontSize: 13),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 14),
//                   Wrap(
//                     crossAxisAlignment: WrapCrossAlignment.center,
//                     spacing: 12,
//                     children: [
//                       Text(
//                         formatPrice(p.discountedPrice),
//                         style: const TextStyle(
//                           fontSize: 26,
//                           fontWeight: FontWeight.w800,
//                           color: blue,
//                         ),
//                       ),
//                       if (p.hasDiscount) ...[
//                         Text(
//                           formatPrice(p.price),
//                           style: const TextStyle(
//                             fontSize: 15,
//                             color: greyText,
//                             decoration: TextDecoration.lineThrough,
//                           ),
//                         ),
//                         Text(
//                           "${p.discountPercent}% OFF",
//                           style: const TextStyle(
//                             color: Color(0xFF2E9E6B),
//                             fontWeight: FontWeight.w700,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                   const SizedBox(height: 14),
//                   Text(
//                     p.description,
//                     style: const TextStyle(
//                       color: greyText,
//                       height: 1.6,
//                       fontSize: 14,
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     "Color: ${p.colors[colorIndex].name}",
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w700,
//                       color: navy,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: List.generate(p.colors.length, (i) {
//                       final selected = i == colorIndex;
//                       return GestureDetector(
//                         onTap: () => setSheet(() => colorIndex = i),
//                         child: Container(
//                           margin: const EdgeInsets.only(right: 12),
//                           padding: const EdgeInsets.all(3),
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: selected ? blue : Colors.transparent,
//                               width: 2,
//                             ),
//                           ),
//                           child: Container(
//                             width: 32,
//                             height: 32,
//                             decoration: BoxDecoration(
//                               color: p.colors[i].color,
//                               shape: BoxShape.circle,
//                               border: Border.all(
//                                 color: const Color(0xFFD0D5DD),
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     }),
//                   ),
//                   const SizedBox(height: 16),
//                   Row(
//                     children: [
//                       const Text(
//                         "Quantity",
//                         style: TextStyle(
//                           fontWeight: FontWeight.w700,
//                           color: navy,
//                         ),
//                       ),
//                       const Spacer(),
//                       qtyControl(
//                         qty,
//                         onMinus: () {
//                           if (qty > 1) setSheet(() => qty--);
//                         },
//                         onPlus: () => setSheet(() => qty++),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(16),
//                           onTap: () {
//                             Navigator.pop(sheetContext);
//                             addToCart(p, qty: qty);
//                           },
//                           child: Container(
//                             height: 54,
//                             alignment: Alignment.center,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(16),
//                               border: Border.all(color: blue, width: 1.5),
//                             ),
//                             child: const Text(
//                               "Add to Cart",
//                               style: TextStyle(
//                                 color: blue,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(16),
//                           onTap: () {
//                             Navigator.pop(sheetContext);
//                             CartStore.instance.addToCart(p, qty: qty);
//                             openCart();
//                           },
//                           child: Container(
//                             height: 54,
//                             alignment: Alignment.center,
//                             decoration: BoxDecoration(
//                               color: blue,
//                               borderRadius: BorderRadius.circular(16),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: blue.withValues(alpha: 0.35),
//                                   blurRadius: 14,
//                                   offset: const Offset(0, 6),
//                                 ),
//                               ],
//                             ),
//                             child: const Text(
//                               "Buy Now",
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget qtyControl(
//     int qty, {
//     required VoidCallback onMinus,
//     required VoidCallback onPlus,
//   }) {
//     Widget button(IconData icon, VoidCallback onTap) => InkWell(
//       borderRadius: BorderRadius.circular(12),
//       onTap: onTap,
//       child: SizedBox(
//         width: 36,
//         height: 36,
//         child: Icon(icon, size: 18, color: blue),
//       ),
//     );

//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFFF2F4F9),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           button(Icons.remove, onMinus),
//           SizedBox(
//             width: 34,
//             child: Text(
//               "$qty",
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontWeight: FontWeight.w700),
//             ),
//           ),
//           button(Icons.add, onPlus),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/product_data.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/widgets/drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Same brand colors as the login page and drawer
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color sky = Color(0xFF38BDF8);
  static const Color greyText = Color(0xFF667085);
  static const Color pageBg = Color(0xFFF5F7FB);

  int _tab = 0; // 0 = Home, 1 = Categories, 2 = Wishlist
  final _searchController = TextEditingController();
  final _bannerController = PageController(viewportFraction: 0.92);
  String _query = "";
  String? _selectedCategory;
  int _bannerIndex = 0;

  final Set<int> _wishlist = {}; // product ids
  final Set<int> _saving = {}; // wishlist requests in progress
  String _sort = "Relevance";
  String _brand = "All brands";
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

  // Promotional banners: title, subtitle, icon, gradient colors
  final List<List<dynamic>> _banners = const [
    [
      "Mega Electronics Sale",
      "Up to 40% off on top gadgets",
      Icons.devices,
      [Color(0xFF2563EB), Color(0xFF38BDF8)],
    ],
    [
      "New Flagship Phones",
      "iPhone 16 Pro, Galaxy S25 & more",
      Icons.smartphone,
      [Color(0xFF101828), Color(0xFF2563EB)],
    ],
    [
      "Level Up Your Gaming",
      "Laptops, controllers & accessories",
      Icons.sports_esports,
      [Color(0xFF7C5CFF), Color(0xFF2563EB)],
    ],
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
    _loadWishlist();
    _loadRecent();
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
    _bannerController.dispose();
    super.dispose();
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
        final liked = await ApiService.instance.toggleWishlist(p.id);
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
    return Scaffold(
      backgroundColor: pageBg,
      drawer: const MyDrawer(),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: blue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Text(
              "TechNova",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                fontFamily: GoogleFonts.lato().fontFamily,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Wishlist",
            onPressed: () => setState(() => _tab = 2),
            icon: Badge(
              isLabelVisible: _wishlist.isNotEmpty,
              label: Text("${_wishlist.length}"),
              child: const Icon(Icons.favorite_border),
            ),
          ),
          IconButton(
            tooltip: "Cart",
            onPressed: openCart,
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text("$cartCount"),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [homeTab(), categoriesTab(), wishlistTab()],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: blue.withValues(alpha: 0.12),
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          if (index == 3) {
            // Profile opens as its own page.
            Navigator.pushNamed(context, MyRoutes.profileRoute);
          } else {
            setState(() => _tab = index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: blue),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: blue),
            label: "Categories",
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: blue),
            label: "Wishlist",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: blue),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  // ---------------- Home tab ----------------
  List<Product> get filteredProducts {
    final q = _query.trim().toLowerCase();
    final list = ProductData.products.where((p) {
      if (_brand != "All brands" && p.brand != _brand) return false;
      final categoryOk =
          _selectedCategory == null || p.category == _selectedCategory;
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
    Widget menu(
      String value,
      List<String> options,
      ValueChanged<String> pick,
    ) => Expanded(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        items: [
          for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
        ],
        onChanged: (v) => setState(() => pick(v!)),
      ),
    );
    final brands = ProductData.products.map((p) => p.brand).toSet().toList()
      ..sort();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          menu(_sort, const [
            "Relevance",
            "Price: low to high",
            "Price: high to low",
            "Top rated",
          ], (v) => _sort = v),
          const SizedBox(width: 16),
          menu(_brand, ["All brands", ...brands], (v) => _brand = v),
        ],
      ),
    );
  }

  Widget homeTab() {
    final isFiltering =
        _query.trim().isNotEmpty ||
        _selectedCategory != null ||
        _sort != "Relevance" ||
        _brand != "All brands";

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Navy header with the search bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          decoration: const BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: "Search phones, laptops, headphones...",
                hintStyle: const TextStyle(color: greyText, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: greyText),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, color: greyText),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = "");
                        },
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        if (!isFiltering) ...[
          const SizedBox(height: 16),
          // Promotional banners
          SizedBox(
            height: 160,
            child: PageView.builder(
              controller: _bannerController,
              itemCount: _banners.length,
              onPageChanged: (i) => setState(() => _bannerIndex = i),
              itemBuilder: (context, i) => promoBanner(_banners[i]),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_banners.length, (i) {
              final active = i == _bannerIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? blue : const Color(0xFFD0D5DD),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
        sectionHeader("Categories"),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: ProductData.categories.length,
            separatorBuilder: (context, i) => const SizedBox(width: 10),
            itemBuilder: (context, i) =>
                categoryChip(ProductData.categories[i]),
          ),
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
          sectionHeader("Featured Products"),
          productRow(ProductData.featured),
          sectionHeader("Special Offers", chip: "Up to 40% OFF"),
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: List<Color>.from(data[3]),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data[0] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data[1] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _tab = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Shop Now",
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            data[2] as IconData,
            size: 80,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }

  Widget sectionHeader(String title, {String? chip}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
      child: Row(
        children: [
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: navy,
              ),
            ),
          ),
          if (chip != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE5484D),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                chip,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget categoryChip(ProductCategory c) {
    final selected = _selectedCategory == c.name;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = selected ? null : c.name;
      }),
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: selected ? blue : c.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                c.icon,
                color: selected ? Colors.white : c.color,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              c.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? blue : navy,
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
            style: const TextStyle(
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
        return GestureDetector(
          onTap: () => setState(() {
            _selectedCategory = c.name;
            _tab = 0; // jump to Home with the filter applied
          }),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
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
                    color: c.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(c.icon, color: c.color, size: 30),
                ),
                const SizedBox(height: 10),
                Text(
                  c.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
                Text(
                  "$count products",
                  style: const TextStyle(fontSize: 12, color: greyText),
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
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: products.length,
        separatorBuilder: (context, i) => const SizedBox(width: 12),
        itemBuilder: (context, i) =>
            SizedBox(width: 172, child: productCard(products[i])),
      ),
    );
  }

  Widget productGrid(List<Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.58,
      ),
      itemBuilder: (context, i) => productCard(products[i]),
    );
  }

  // Image from the internet with a loader and an icon fallback.
  Widget productImage(String url, {BoxFit fit = BoxFit.cover}) {
    return Container(
      color: const Color(0xFFEAF1FF),
      child: Image.network(
        url,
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
        errorBuilder: (context, error, stack) =>
            const Center(child: Icon(Icons.devices, size: 48, color: blue)),
      ),
    );
  }

  Widget productCard(Product p) {
    final liked = _wishlist.contains(p.id);
    return GestureDetector(
      onTap: () => showProduct(p),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14101828),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: productImage(p.imageUrl)),
                  if (p.hasDiscount)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5484D),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "${p.discountPercent}% OFF",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => toggleWishlist(p),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            liked ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(liked),
                            size: 18,
                            color: liked ? const Color(0xFFE5484D) : greyText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        "${p.rating}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          " (${p.reviews})",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: greyText),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        formatPrice(p.discountedPrice),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: blue,
                        ),
                      ),
                      if (p.hasDiscount) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            formatPrice(p.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: greyText,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => addToCart(p),
                    child: Container(
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_shopping_cart,
                            size: 15,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            "Add to Cart",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
                      child: productImage(p.imageUrl),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    p.category.toUpperCase(),
                    style: const TextStyle(
                      color: blue,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.name,
                    style: const TextStyle(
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
                        style: const TextStyle(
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
                  const SizedBox(height: 16),
                  Text(
                    "Color: ${p.colors[colorIndex].name}",
                    style: const TextStyle(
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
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
                            child: const Text(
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

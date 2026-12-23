// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/services/api_service.dart';
// import 'package:flutter_application_1/services/auth_services.dart';
// import 'package:flutter_application_1/utils/cart_store.dart';
// import 'package:flutter_application_1/utils/routes.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   // Same brand colors as the login page
//   static const Color navy = Color(0xFF101828);
//   static const Color blue = Color(0xFF2563EB);
//   static const Color sky = Color(0xFF38BDF8);
//   static const Color greyText = Color(0xFF667085);

//   // Profile details: they come from MariaDB through the API.
//   String fullName = "";
//   String email = "";
//   String phone = "";
//   String address = "";
//   String photo = "";
//   int ordersCount = 0;
//   int wishlistCount = 0;
//   int cartCount = 0;

//   bool loading = true;
//   String? loadError;

//   @override
//   void initState() {
//     super.initState();

//     // Show what we already know (saved at login) instantly...
//     final saved = ApiService.instance.user;
//     if (saved != null) _apply(saved);

//     // ...then fetch the fresh data from the database.
//     WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
//   }

//   void _apply(Map<String, dynamic> p) {
//     fullName = (p['name'] as String?) ?? "";
//     email = (p['email'] as String?) ?? "";
//     phone = (p['phone'] as String?) ?? "";
//     address = (p['address'] as String?) ?? "";
//     photo = (p['photo'] as String?) ?? "";
//     ordersCount = ((p['orders_count'] as num?) ?? ordersCount).toInt();
//     wishlistCount = ((p['wishlist_count'] as num?) ?? wishlistCount).toInt();
//     cartCount = ((p['cart_count'] as num?) ?? cartCount).toInt();
//   }

//   void _goToLogin() {
//     Navigator.pushNamedAndRemoveUntil(
//       context,
//       MyRoutes.loginRoute,
//       (route) => false,
//     );
//   }

//   Future<void> _loadProfile() async {
//     if (!ApiService.instance.isLoggedIn) {
//       _goToLogin();
//       return;
//     }
//     setState(() {
//       loading = true;
//       loadError = null;
//     });
//     try {
//       final p = await ApiService.instance.getProfile();
//       if (!mounted) return;
//       setState(() {
//         _apply(p);
//         loading = false;
//       });
//     } on ApiException catch (e) {
//       if (!mounted) return;
//       if (e.statusCode == 401) {
//         _goToLogin(); // token expired / revoked
//         return;
//       }
//       setState(() {
//         loading = false;
//         loadError = e.message;
//       });
//     }
//   }

//   Future<void> _logout() async {
//     await ApiService.instance.logout();
//     CartStore.instance
//         .clearCart(); // works with your current and the new CartStore
//     try {
//       await AuthService().signOut();
//     } catch (_) {}
//     if (!mounted) return;
//     _goToLogin();
//   }

//   void comingSoon(String title) {
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(content: Text("$title - coming soon")));
//   }

//   // Dialog to edit name, email, phone and address. Saved in MariaDB.
//   void editProfile() {
//     final nameController = TextEditingController(text: fullName);
//     final emailController = TextEditingController(text: email);
//     final phoneController = TextEditingController(text: phone);
//     final addressController = TextEditingController(text: address);
//     final dialogKey = GlobalKey<FormState>();
//     bool saving = false;

//     showDialog(
//       context: context,
//       builder: (dialogContext) => StatefulBuilder(
//         builder: (dialogContext, setDialog) => AlertDialog(
//           title: const Text("Edit Profile"),
//           content: SingleChildScrollView(
//             child: Form(
//               key: dialogKey,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextFormField(
//                     controller: nameController,
//                     decoration: dialogDecoration(
//                       "Full Name",
//                       Icons.person_outline,
//                     ),
//                     validator: (v) => (v == null || v.trim().length < 3)
//                         ? "Enter a valid name"
//                         : null,
//                   ),
//                   const SizedBox(height: 12),
//                   TextFormField(
//                     controller: emailController,
//                     keyboardType: TextInputType.emailAddress,
//                     decoration: dialogDecoration("Email", Icons.email_outlined),
//                     validator: (v) =>
//                         (v == null ||
//                             !RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$')
//                                 .hasMatch(v.trim()))
//                         ? "Enter a valid email"
//                         : null,
//                   ),
//                   const SizedBox(height: 12),
//                   TextFormField(
//                     controller: phoneController,
//                     keyboardType: TextInputType.phone,
//                     maxLength: 10,
//                     decoration: dialogDecoration(
//                       "Mobile",
//                       Icons.phone_outlined,
//                     ),
//                     // Google users may not have a number yet, so empty is allowed.
//                     validator: (v) =>
//                         (v != null &&
//                             v.isNotEmpty &&
//                             !RegExp(r'^[6-9]\d{9}$').hasMatch(v))
//                         ? "Enter a valid 10-digit number"
//                         : null,
//                   ),
//                   const SizedBox(height: 12),
//                   TextFormField(
//                     controller: addressController,
//                     maxLines: 2,
//                     decoration: dialogDecoration(
//                       "Address",
//                       Icons.location_on_outlined,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: saving ? null : () => Navigator.pop(dialogContext),
//               child: const Text("Cancel"),
//             ),
//             FilledButton(
//               style: FilledButton.styleFrom(backgroundColor: blue),
//               onPressed: saving
//                   ? null
//                   : () async {
//                       if (!dialogKey.currentState!.validate()) return;
//                       setDialog(() => saving = true);
//                       try {
//                         final u = await ApiService.instance.updateProfile(
//                           name: nameController.text.trim(),
//                           email: emailController.text.trim(),
//                           phone: phoneController.text.trim(),
//                           address: addressController.text.trim(),
//                         );
//                         if (!mounted) return;
//                         setState(() => _apply(u));
//                         if (dialogContext.mounted) Navigator.pop(dialogContext);
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Profile updated")),
//                         );
//                       } on ApiException catch (e) {
//                         if (dialogContext.mounted) {
//                           setDialog(() => saving = false);
//                         }
//                         if (!mounted) return;
//                         ScaffoldMessenger.of(context)
//                             .showSnackBar(SnackBar(content: Text(e.message)));
//                       }
//                     },
//               child: saving
//                   ? const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : const Text("Save"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   InputDecoration dialogDecoration(String label, IconData icon) {
//     return InputDecoration(
//       labelText: label,
//       counterText: "",
//       prefixIcon: Icon(icon, color: greyText),
//       filled: true,
//       fillColor: const Color(0xFFF2F4F9),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;

//     return Scaffold(
//       backgroundColor: navy,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // ---------- Gradient header with avatar ----------
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.only(bottom: 28),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [navy, Color(0xFF1D3A8A)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: SafeArea(
//                 bottom: false,
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         IconButton(
//                           onPressed: () => Navigator.pop(context),
//                           icon: const Icon(
//                             Icons.arrow_back,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const Expanded(
//                           child: Text(
//                             "My Profile",
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: fullName.isEmpty ? null : editProfile,
//                           icon: const Icon(
//                             Icons.edit_outlined,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Stack(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(4),
//                           decoration: const BoxDecoration(
//                             color: sky,
//                             shape: BoxShape.circle,
//                           ),
//                           child: ClipOval(child: avatar()),
//                         ),
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: GestureDetector(
//                             onTap: () => comingSoon("Change photo"),
//                             child: Container(
//                               padding: const EdgeInsets.all(7),
//                               decoration: BoxDecoration(
//                                 color: blue,
//                                 shape: BoxShape.circle,
//                                 border: Border.all(
//                                   color: Colors.white,
//                                   width: 2,
//                                 ),
//                               ),
//                               child: const Icon(
//                                 Icons.camera_alt,
//                                 size: 16,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 14),
//                     Text(
//                       fullName.isEmpty ? "Loading..." : fullName,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 22,
//                         fontWeight: FontWeight.w800,
//                         fontFamily: GoogleFonts.lato().fontFamily,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       email,
//                       style: TextStyle(
//                         color: Colors.white.withValues(alpha: 0.8),
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // ---------- White sheet ----------
//             Container(
//               width: double.infinity,
//               constraints: BoxConstraints(minHeight: screenHeight * 0.55),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//               ),
//               padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
//               child: Center(
//                 child: ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 520),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       if (loading && fullName.isEmpty)
//                         const Padding(
//                           padding: EdgeInsets.symmetric(vertical: 40),
//                           child: Center(child: CircularProgressIndicator()),
//                         ),
//                       if (loadError != null) errorBanner(),
//                       // Stats (real numbers from the database)
//                       Row(
//                         children: [
//                           statBox("$ordersCount", "Orders"),
//                           const SizedBox(width: 12),
//                           statBox("$wishlistCount", "Wishlist"),
//                           const SizedBox(width: 12),
//                           statBox("$cartCount", "In Cart"),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//                       const Text(
//                         "Personal Information",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           color: navy,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       infoTile(Icons.person_outline, "Full Name", fullName),
//                       infoTile(Icons.email_outlined, "Email", email),
//                       infoTile(
//                         Icons.phone_outlined,
//                         "Mobile",
//                         phone.isEmpty ? "Not added yet" : "+91 $phone",
//                       ),
//                       infoTile(
//                         Icons.location_on_outlined,
//                         "Address",
//                         address.isEmpty ? "Not added yet" : address,
//                       ),
//                       const SizedBox(height: 20),
//                       const Text(
//                         "My Account",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           color: navy,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       menuTile(
//                         Icons.inventory_2_outlined,
//                         "My Orders",
//                         onTap: () =>
//                             Navigator.pushNamed(context, MyRoutes.ordersRoute),
//                       ),
//                       menuTile(Icons.favorite_border, "My Wishlist"),
//                       menuTile(Icons.location_city_outlined, "Saved Addresses"),
//                       menuTile(Icons.credit_card_outlined, "Payment Methods"),
//                       menuTile(Icons.lock_outline, "Change Password"),
//                       const SizedBox(height: 20),
//                       bigButton(
//                         label: "Edit Profile",
//                         icon: Icons.edit_outlined,
//                         filled: true,
//                         onTap: fullName.isEmpty ? () {} : editProfile,
//                       ),
//                       const SizedBox(height: 12),
//                       bigButton(
//                         label: "Logout",
//                         icon: Icons.logout,
//                         filled: false,
//                         onTap: _logout,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Google users have a photo; email/password users get a simple icon.
//   Widget avatar() {
//     const size = 104.0;
//     Widget fallback() => Container(
//       width: size,
//       height: size,
//       color: Colors.white,
//       child: Center(
//         child: fullName.isEmpty
//             ? const Icon(Icons.person, size: 60, color: blue)
//             : Text(
//                 fullName.trim()[0].toUpperCase(),
//                 style: const TextStyle(
//                   fontSize: 44,
//                   fontWeight: FontWeight.w800,
//                   color: blue,
//                 ),
//               ),
//       ),
//     );
//     if (photo.isEmpty) return fallback();
//     return Image.network(
//       photo,
//       width: size,
//       height: size,
//       fit: BoxFit.cover,
//       errorBuilder: (context, error, stack) => fallback(),
//     );
//   }

//   Widget errorBanner() {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFEE4E2),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.error_outline, color: Color(0xFFE5484D)),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               loadError!,
//               style: const TextStyle(color: Color(0xFFB42318), fontSize: 13),
//             ),
//           ),
//           TextButton(onPressed: _loadProfile, child: const Text("Retry")),
//         ],
//       ),
//     );
//   }

//   Widget statBox(String value, String label) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         decoration: BoxDecoration(
//           color: blue.withValues(alpha: 0.08),
//           borderRadius: BorderRadius.circular(18),
//         ),
//         child: Column(
//           children: [
//             Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.w800,
//                 color: blue,
//               ),
//             ),
//             const SizedBox(height: 2),
//             Text(label, style: const TextStyle(color: greyText, fontSize: 12)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget infoTile(IconData icon, String title, String value) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF2F4F9),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: blue.withValues(alpha: 0.1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: blue, size: 20),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(color: greyText, fontSize: 12),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value.isEmpty ? "-" : value,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: navy,
//                     fontSize: 14,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget menuTile(IconData icon, String title, {VoidCallback? onTap}) {
//     return ListTile(
//       contentPadding: EdgeInsets.zero,
//       onTap: onTap ?? () => comingSoon(title),
//       leading: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: blue.withValues(alpha: 0.1),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Icon(icon, color: blue, size: 22),
//       ),
//       title: Text(
//         title,
//         style: const TextStyle(
//           fontWeight: FontWeight.w500,
//           fontSize: 14,
//           color: navy,
//         ),
//       ),
//       trailing: const Icon(Icons.chevron_right, color: greyText),
//     );
//   }

//   Widget bigButton({
//     required String label,
//     required IconData icon,
//     required bool filled,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(16),
//       onTap: onTap,
//       child: Container(
//         height: 54,
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: filled ? blue : Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: filled ? null : Border.all(color: const Color(0xFFD0D5DD)),
//           boxShadow: filled
//               ? [
//                   BoxShadow(
//                     color: blue.withValues(alpha: 0.35),
//                     blurRadius: 14,
//                     offset: const Offset(0, 6),
//                   ),
//                 ]
//               : null,
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: filled ? Colors.white : navy),
//             const SizedBox(width: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 color: filled ? Colors.white : navy,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/utils/routes.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   // Same brand colors as the login page
//   static const Color navy = Color(0xFF101828);
//   static const Color blue = Color(0xFF2563EB);
//   static const Color sky = Color(0xFF38BDF8);
//   static const Color greyText = Color(0xFF667085);

//   final String imageUrl =
//       "https://i.pinimg.com/236x/8c/a8/35/8ca835118467e30894cc98745365085f.jpg";

//   // Profile details (dummy data, editable with the Edit button)
//   String fullName = "Neel Bhavsar";
//   String email = "neel@gmail.com";
//   String phone = "9876543210";
//   String address = "Vadodara, Gujarat, India";

//   void comingSoon(String title) {
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(content: Text("$title - coming soon")));
//   }

//   // Dialog to edit name, email and phone.
//   void editProfile() {
//     final nameController = TextEditingController(text: fullName);
//     final emailController = TextEditingController(text: email);
//     final phoneController = TextEditingController(text: phone);
//     final dialogKey = GlobalKey<FormState>();

//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text("Edit Profile"),
//         content: SingleChildScrollView(
//           child: Form(
//             key: dialogKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextFormField(
//                   controller: nameController,
//                   decoration: dialogDecoration("Full Name", Icons.person_outline),
//                   validator: (v) => (v == null || v.trim().length < 3)
//                       ? "Enter a valid name"
//                       : null,
//                 ),
//                 const SizedBox(height: 12),
//                 TextFormField(
//                   controller: emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   decoration: dialogDecoration("Email", Icons.email_outlined),
//                   validator: (v) =>
//                       (v == null || !RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v.trim()))
//                           ? "Enter a valid email"
//                           : null,
//                 ),
//                 const SizedBox(height: 12),
//                 TextFormField(
//                   controller: phoneController,
//                   keyboardType: TextInputType.phone,
//                   maxLength: 10,
//                   decoration: dialogDecoration("Mobile", Icons.phone_outlined),
//                   validator: (v) =>
//                       (v == null || !RegExp(r'^[6-9]\d{9}$').hasMatch(v))
//                           ? "Enter a valid 10-digit number"
//                           : null,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text("Cancel"),
//           ),
//           FilledButton(
//             style: FilledButton.styleFrom(backgroundColor: blue),
//             onPressed: () {
//               if (!dialogKey.currentState!.validate()) return;
//               setState(() {
//                 fullName = nameController.text.trim();
//                 email = emailController.text.trim();
//                 phone = phoneController.text.trim();
//               });
//               Navigator.pop(dialogContext);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Profile updated")),
//               );
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   InputDecoration dialogDecoration(String label, IconData icon) {
//     return InputDecoration(
//       labelText: label,
//       counterText: "",
//       prefixIcon: Icon(icon, color: greyText),
//       filled: true,
//       fillColor: const Color(0xFFF2F4F9),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;

//     return Scaffold(
//       backgroundColor: navy,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // ---------- Gradient header with avatar ----------
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.only(bottom: 28),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [navy, Color(0xFF1D3A8A)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: SafeArea(
//                 bottom: false,
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         IconButton(
//                           onPressed: () => Navigator.pop(context),
//                           icon: const Icon(Icons.arrow_back, color: Colors.white),
//                         ),
//                         const Expanded(
//                           child: Text(
//                             "My Profile",
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: editProfile,
//                           icon: const Icon(Icons.edit_outlined, color: Colors.white),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Stack(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(4),
//                           decoration: const BoxDecoration(
//                             color: sky,
//                             shape: BoxShape.circle,
//                           ),
//                           child: ClipOval(
//                             child: Image.network(
//                               imageUrl,
//                               width: 104,
//                               height: 104,
//                               fit: BoxFit.cover,
//                               errorBuilder: (context, error, stack) => Container(
//                                 width: 104,
//                                 height: 104,
//                                 color: Colors.white,
//                                 child: const Icon(Icons.person, size: 60, color: blue),
//                               ),
//                             ),
//                           ),
//                         ),
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: GestureDetector(
//                             onTap: () => comingSoon("Change photo"),
//                             child: Container(
//                               padding: const EdgeInsets.all(7),
//                               decoration: BoxDecoration(
//                                 color: blue,
//                                 shape: BoxShape.circle,
//                                 border: Border.all(color: Colors.white, width: 2),
//                               ),
//                               child: const Icon(
//                                 Icons.camera_alt,
//                                 size: 16,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 14),
//                     Text(
//                       fullName,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 22,
//                         fontWeight: FontWeight.w800,
//                         fontFamily: GoogleFonts.lato().fontFamily,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       email,
//                       style: TextStyle(
//                         color: Colors.white.withValues(alpha: 0.8),
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // ---------- White sheet ----------
//             Container(
//               width: double.infinity,
//               constraints: BoxConstraints(minHeight: screenHeight * 0.55),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//               ),
//               padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
//               child: Center(
//                 child: ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 520),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Stats
//                       Row(
//                         children: [
//                           statBox("12", "Orders"),
//                           const SizedBox(width: 12),
//                           statBox("8", "Wishlist"),
//                           const SizedBox(width: 12),
//                           statBox("3", "In Cart"),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//                       const Text(
//                         "Personal Information",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           color: navy,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       infoTile(Icons.person_outline, "Full Name", fullName),
//                       infoTile(Icons.email_outlined, "Email", email),
//                       infoTile(Icons.phone_outlined, "Mobile", "+91 $phone"),
//                       infoTile(Icons.location_on_outlined, "Address", address),
//                       const SizedBox(height: 20),
//                       const Text(
//                         "My Account",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           color: navy,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       menuTile(Icons.inventory_2_outlined, "My Orders"),
//                       menuTile(Icons.favorite_border, "My Wishlist"),
//                       menuTile(Icons.location_city_outlined, "Saved Addresses"),
//                       menuTile(Icons.credit_card_outlined, "Payment Methods"),
//                       menuTile(Icons.lock_outline, "Change Password"),
//                       const SizedBox(height: 20),
//                       // Edit + Logout buttons (same style as login buttons)
//                       bigButton(
//                         label: "Edit Profile",
//                         icon: Icons.edit_outlined,
//                         filled: true,
//                         onTap: editProfile,
//                       ),
//                       const SizedBox(height: 12),
//                       bigButton(
//                         label: "Logout",
//                         icon: Icons.logout,
//                         filled: false,
//                         onTap: () => Navigator.pushNamedAndRemoveUntil(
//                           context,
//                           MyRoutes.loginRoute,
//                           (route) => false,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget statBox(String value, String label) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         decoration: BoxDecoration(
//           color: blue.withValues(alpha: 0.08),
//           borderRadius: BorderRadius.circular(18),
//         ),
//         child: Column(
//           children: [
//             Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.w800,
//                 color: blue,
//               ),
//             ),
//             const SizedBox(height: 2),
//             Text(label, style: const TextStyle(color: greyText, fontSize: 12)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget infoTile(IconData icon, String title, String value) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF2F4F9),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: blue.withValues(alpha: 0.1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: blue, size: 20),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: const TextStyle(color: greyText, fontSize: 12)),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: navy,
//                     fontSize: 14,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget menuTile(IconData icon, String title) {
//     return ListTile(
//       contentPadding: EdgeInsets.zero,
//       onTap: () => comingSoon(title),
//       leading: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: blue.withValues(alpha: 0.1),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Icon(icon, color: blue, size: 22),
//       ),
//       title: Text(
//         title,
//         style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: navy),
//       ),
//       trailing: const Icon(Icons.chevron_right, color: greyText),
//     );
//   }

//   Widget bigButton({
//     required String label,
//     required IconData icon,
//     required bool filled,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(16),
//       onTap: onTap,
//       child: Container(
//         height: 54,
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: filled ? blue : Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: filled ? null : Border.all(color: const Color(0xFFD0D5DD)),
//           boxShadow: filled
//               ? [
//                   BoxShadow(
//                     color: blue.withValues(alpha: 0.35),
//                     blurRadius: 14,
//                     offset: const Offset(0, 6),
//                   ),
//                 ]
//               : null,
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: filled ? Colors.white : navy),
//             const SizedBox(width: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 color: filled ? Colors.white : navy,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter_application_1/widgets/password_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_services.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Same brand colors as the login page
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color sky = Color(0xFF38BDF8);
  static const Color greyText = Color(0xFF667085);

  // Profile details: they come from MariaDB through the API.
  String fullName = "";
  String email = "";
  String phone = "";
  String address = "";
  String photo = "";
  int ordersCount = 0;
  int wishlistCount = 0;
  int cartCount = 0;

  bool loading = true;
  String? loadError;

  @override
  void initState() {
    super.initState();

    // Show what we already know (saved at login) instantly...
    final saved = ApiService.instance.user;
    if (saved != null) _apply(saved);

    // ...then fetch the fresh data from the database.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  void _apply(Map<String, dynamic> p) {
    fullName = (p['name'] as String?) ?? "";
    email = (p['email'] as String?) ?? "";
    phone = (p['phone'] as String?) ?? "";
    address = (p['address'] as String?) ?? "";
    photo = (p['photo'] as String?) ?? "";
    ordersCount = ((p['orders_count'] as num?) ?? ordersCount).toInt();
    wishlistCount = ((p['wishlist_count'] as num?) ?? wishlistCount).toInt();
    cartCount = ((p['cart_count'] as num?) ?? cartCount).toInt();
  }

  void _goToLogin() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      MyRoutes.loginRoute,
      (route) => false,
    );
  }

  Future<void> _loadProfile() async {
    if (!ApiService.instance.isLoggedIn) {
      _goToLogin();
      return;
    }
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final p = await ApiService.instance.getProfile();
      if (!mounted) return;
      setState(() {
        _apply(p);
        loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _goToLogin(); // token expired / revoked
        return;
      }
      setState(() {
        loading = false;
        loadError = e.message;
      });
    }
  }

  Future<void> _logout() async {
    await ApiService.instance.logout();
    CartStore.instance
        .clearCart(); // works with your current and the new CartStore
    try {
      await AuthService().signOut();
    } catch (_) {}
    if (!mounted) return;
    _goToLogin();
  }

  void comingSoon(String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text("$title - coming soon")));
  }

  // Dialog to edit name, email, phone and address. Saved in MariaDB.
  void editProfile() {
    final nameController = TextEditingController(text: fullName);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    final addressController = TextEditingController(text: address);
    final dialogKey = GlobalKey<FormState>();
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialog) => AlertDialog(
          title: const Text("Edit Profile"),
          content: SingleChildScrollView(
            child: Form(
              key: dialogKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: dialogDecoration(
                      "Full Name",
                      Icons.person_outline,
                    ),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? "Enter a valid name"
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: dialogDecoration("Email", Icons.email_outlined),
                    validator: (v) =>
                        (v == null ||
                            !RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$')
                                .hasMatch(v.trim()))
                        ? "Enter a valid email"
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: dialogDecoration(
                      "Mobile",
                      Icons.phone_outlined,
                    ),
                    // Google users may not have a number yet, so empty is allowed.
                    validator: (v) =>
                        (v != null &&
                            v.isNotEmpty &&
                            !RegExp(r'^[6-9]\d{9}$').hasMatch(v))
                        ? "Enter a valid 10-digit number"
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    maxLines: 2,
                    decoration: dialogDecoration(
                      "Address",
                      Icons.location_on_outlined,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: blue),
              onPressed: saving
                  ? null
                  : () async {
                      if (!dialogKey.currentState!.validate()) return;
                      setDialog(() => saving = true);
                      try {
                        final u = await ApiService.instance.updateProfile(
                          name: nameController.text.trim(),
                          email: emailController.text.trim(),
                          phone: phoneController.text.trim(),
                          address: addressController.text.trim(),
                        );
                        if (!mounted) return;
                        setState(() => _apply(u));
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Profile updated")),
                        );
                      } on ApiException catch (e) {
                        if (dialogContext.mounted) {
                          setDialog(() => saving = false);
                        }
                        if (!mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(e.message)));
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration dialogDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      counterText: "",
      prefixIcon: Icon(icon, color: greyText),
      filled: true,
      fillColor: const Color(0xFFF2F4F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: navy,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------- Gradient header with avatar ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [navy, Color(0xFF1D3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            "My Profile",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: fullName.isEmpty ? null : editProfile,
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: sky,
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(child: avatar()),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () => comingSoon("Change photo"),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: blue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      fullName.isEmpty ? "Loading..." : fullName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFamily: GoogleFonts.lato().fontFamily,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ---------- White sheet ----------
            Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: screenHeight * 0.55),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (loading && fullName.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (loadError != null) errorBanner(),
                      // Stats (real numbers from the database)
                      Row(
                        children: [
                          statBox("$ordersCount", "Orders"),
                          const SizedBox(width: 12),
                          statBox("$wishlistCount", "Wishlist"),
                          const SizedBox(width: 12),
                          statBox("$cartCount", "In Cart"),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "Personal Information",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      infoTile(Icons.person_outline, "Full Name", fullName),
                      infoTile(Icons.email_outlined, "Email", email),
                      infoTile(
                        Icons.phone_outlined,
                        "Mobile",
                        phone.isEmpty ? "Not added yet" : "+91 $phone",
                      ),
                      infoTile(
                        Icons.location_on_outlined,
                        "Address",
                        address.isEmpty ? "Not added yet" : address,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "My Account",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      menuTile(
                        Icons.inventory_2_outlined,
                        "My Orders",
                        onTap: () =>
                            Navigator.pushNamed(context, MyRoutes.ordersRoute),
                      ),
                      menuTile(Icons.favorite_border, "My Wishlist"),
                      menuTile(Icons.location_city_outlined, "Saved Addresses"),
                      menuTile(Icons.credit_card_outlined, "Payment Methods"),
                      menuTile(
                        Icons.lock_outline,
                        "Change Password",
                        onTap: () async {
                          if (await showChangePassword(context)) {
                            await _logout();
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      bigButton(
                        label: "Edit Profile",
                        icon: Icons.edit_outlined,
                        filled: true,
                        onTap: fullName.isEmpty ? () {} : editProfile,
                      ),
                      const SizedBox(height: 12),
                      bigButton(
                        label: "Logout",
                        icon: Icons.logout,
                        filled: false,
                        onTap: _logout,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Google users have a photo; email/password users get a simple icon.
  Widget avatar() {
    const size = 104.0;
    Widget fallback() => Container(
      width: size,
      height: size,
      color: Colors.white,
      child: Center(
        child: fullName.isEmpty
            ? const Icon(Icons.person, size: 60, color: blue)
            : Text(
                fullName.trim()[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: blue,
                ),
              ),
      ),
    );
    if (photo.isEmpty) return fallback();
    return Image.network(
      photo,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => fallback(),
    );
  }

  Widget errorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE4E2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFE5484D)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              loadError!,
              style: const TextStyle(color: Color(0xFFB42318), fontSize: 13),
            ),
          ),
          TextButton(onPressed: _loadProfile, child: const Text("Retry")),
        ],
      ),
    );
  }

  Widget statBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: blue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: blue,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: greyText, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget infoTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: blue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: greyText, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? "-" : value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: navy,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget menuTile(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap ?? () => comingSoon(title),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: blue, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: navy,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: greyText),
    );
  }

  Widget bigButton({
    required String label,
    required IconData icon,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? blue : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: filled ? null : Border.all(color: const Color(0xFFD0D5DD)),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: blue.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: filled ? Colors.white : navy),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: filled ? Colors.white : navy,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

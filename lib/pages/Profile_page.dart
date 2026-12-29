import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/widgets/address_map_picker.dart';
import 'package:flutter_application_1/widgets/password_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_services.dart';
import 'package:flutter_application_1/utils/api_config.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Same brand colors as the login page
  Color get navy => FestivalThemeManager.instance.currentTheme.primaryDark;
  Color get blue => FestivalThemeManager.instance.currentTheme.accent;
  Color get sky => FestivalThemeManager.instance.currentTheme.secondaryAccent;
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
  bool uploadingPhoto = false;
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

  Future<void> _pickAndUploadPhoto() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: blue),
                title: const Text("Choose from Gallery / Files"),
                onTap: () => Navigator.pop(sheetContext, 'gallery'),
              ),
              ListTile(
                leading: Icon(Icons.camera_alt_outlined, color: blue),
                title: const Text("Take a Photo"),
                onTap: () => Navigator.pop(sheetContext, 'camera'),
              ),
              if (photo.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    "Remove Photo",
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () => Navigator.pop(sheetContext, 'remove'),
                ),
            ],
          ),
        ),
      ),
    );

    if (action == null) return;

    if (action == 'remove') {
      setState(() => uploadingPhoto = true);
      try {
        final u = await ApiService.instance.removeProfilePhoto();
        if (!mounted) return;
        setState(() => _apply(u));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text("Profile photo removed")));
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      } finally {
        if (mounted) setState(() => uploadingPhoto = false);
      }
      return;
    }

    final source =
        action == 'camera' ? ImageSource.camera : ImageSource.gallery;
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text("Could not open picker: $e")));
      return;
    }

    if (picked == null) return;

    setState(() => uploadingPhoto = true);
    try {
      final bytes = await picked.readAsBytes();
      final u = await ApiService.instance.uploadProfilePhoto(
        bytes,
        picked.name,
      );
      if (!mounted) return;
      setState(() => _apply(u));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text("Profile photo updated")));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text("Could not upload profile photo.")),
        );
    } finally {
      if (mounted) setState(() => uploadingPhoto = false);
    }
  }

  Future<void> _pickAddressFromMap() async {
    final picked = await showAddressMapPicker(
      context,
      initialAddress: address,
    );
    if (picked == null || !mounted) return;

    try {
      final u = await ApiService.instance.updateProfile(
        name: fullName,
        email: email,
        phone: phone,
        address: picked,
      );
      if (!mounted) return;
      setState(() => _apply(u));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text("Delivery address updated")),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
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
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final picked = await showAddressMapPicker(
                          dialogContext,
                          initialAddress: addressController.text,
                        );
                        if (picked != null) {
                          addressController.text = picked;
                        }
                      },
                      icon: const Icon(Icons.my_location, size: 18),
                      label: const Text("Pick on Map"),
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
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [navy, const Color(0xFF1D3A8A)],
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
                          decoration: BoxDecoration(
                            color: sky,
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(child: avatar()),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: uploadingPhoto ? null : _pickAndUploadPhoto,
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
                              child: uploadingPhoto
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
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
                      Text(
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
                      Text(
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
                      menuTile(
                        Icons.location_city_outlined,
                        "Saved Addresses",
                        onTap: fullName.isEmpty ? null : _pickAddressFromMap,
                      ),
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
            ? Icon(Icons.person, size: 60, color: blue)
            : Text(
                fullName.trim()[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: blue,
                ),
              ),
      ),
    );
    final resolved = ApiConfig.resolveUrl(photo);
    if (resolved.isEmpty) return fallback();
    return Image.network(
      resolved,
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
              style: TextStyle(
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
                  style: TextStyle(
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
    return Material(
      color: Colors.transparent,
      child: ListTile(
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
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: navy,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: greyText),
      ),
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

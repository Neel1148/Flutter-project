import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/payment_service.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:flutter_application_1/widgets/address_map_picker.dart';
import 'package:flutter_application_1/widgets/product_image.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  static bool _paying = false; // stops double taps

  // Same brand colors as the other pages
  Color get navy => FestivalThemeManager.instance.currentTheme.primaryDark;
  Color get blue => FestivalThemeManager.instance.currentTheme.accent;
  static const Color greyText = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    final store = CartStore.instance;

    return Scaffold(
      backgroundColor: navy,
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = store.items;
          return Column(
            children: [
              // ---------- Gradient header ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: FestivalThemeManager.instance.currentTheme.headerGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      Expanded(
                        child: Text(
                          "My Cart (${store.cartCount})",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      items.isEmpty
                          ? const SizedBox(width: 48)
                          : IconButton(
                              tooltip: "Clear cart",
                              onPressed: store.clearCart,
                              icon: const Icon(
                                Icons.delete_sweep_outlined,
                                color: Colors.white,
                              ),
                            ),
                    ],
                  ),
                ),
              ),
              // ---------- White sheet ----------
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F7FB),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    child: items.isEmpty
                        ? emptyCart(context)
                        : Column(
                            children: [
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 600,
                                    ),
                                    child: ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        20,
                                        16,
                                        12,
                                      ),
                                      itemCount: items.length,
                                      separatorBuilder: (context, i) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, i) =>
                                          cartTile(items[i]),
                                    ),
                                  ),
                                ),
                              ),
                              summary(context, store),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget emptyCart(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: blue.withValues(alpha: 0.1),
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 56,
                color: blue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Your cart is empty",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Add some awesome gadgets to get started.",
              textAlign: TextAlign.center,
              style: TextStyle(color: greyText),
            ),
            const SizedBox(height: 22),
            blueButton("Start Shopping", () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  // One product row in the cart (swipe left to remove, or tap the bin).
  Widget cartTile(CartItem item) {
    final p = item.product;
    return Dismissible(
      key: ValueKey(p.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => CartStore.instance.remove(p),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFE5484D),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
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
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(width: 88, height: 88, child: thumb(p.imageUrl, productId: p.id)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        formatPrice(p.discountedPrice),
                        style: TextStyle(
                          color: blue,
                          fontWeight: FontWeight.w700,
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
                  Row(
                    children: [
                      qtyControl(
                        item.quantity,
                        onMinus: () => CartStore.instance.changeQuantity(p, -1),
                        onPlus: () => CartStore.instance.changeQuantity(p, 1),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: "Remove",
                        visualDensity: VisualDensity.compact,
                        onPressed: () => CartStore.instance.remove(p),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Color(0xFFE5484D),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Price details + Checkout button at the bottom.
  Widget summary(BuildContext context, CartStore store) {
    final savings = store.cartOriginalTotal - store.cartTotal;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A101828),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  priceRow(
                    "Price (${store.cartCount} items)",
                    formatPrice(store.cartOriginalTotal),
                  ),
                  priceRow(
                    "Discount",
                    "- ${formatPrice(savings)}",
                    color: const Color(0xFF2E9E6B),
                  ),
                  priceRow("Delivery", "FREE", color: const Color(0xFF2E9E6B)),
                  const Divider(height: 20),
                  priceRow(
                    "Total Amount",
                    formatPrice(store.cartTotal),
                    bold: true,
                  ),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<Map<String, dynamic>?>(
                    valueListenable: ApiService.instance.userNotifier,
                    builder: (context, user, _) {
                      final addr = ((user?['address'] as String?) ?? '').trim();
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickCheckoutAddress(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 18,
                                color: blue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  addr.isEmpty
                                      ? "Add delivery address on map"
                                      : addr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: addr.isEmpty ? greyText : navy,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                addr.isEmpty ? "Add" : "Change",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: blue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  blueButton("Checkout", () => checkout(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget priceRow(
    String label,
    String value, {
    Color? color,
    bool bold = false,
  }) {
    final style = TextStyle(
      fontSize: bold ? 17 : 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: color ?? navy,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  Future<void> _pickCheckoutAddress(BuildContext context) async {
    final user = ApiService.instance.user;
    final current = ((user?['address'] as String?) ?? '').trim();
    final picked = await showAddressMapPicker(context, initialAddress: current);
    if (picked == null || !context.mounted) return;

    try {
      await ApiService.instance.updateProfile(
        name: (user?['name'] as String?) ?? 'User',
        email: (user?['email'] as String?) ?? '',
        phone: (user?['phone'] as String?) ?? '',
        address: picked,
      );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  // Creates the order, then shows a success dialog.
  Future<void> checkout(BuildContext context) async {
    if (_paying) return;
    _paying = true;

    final messenger = ScaffoldMessenger.of(context);
    void show(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    final Order order;
    String? paymentId;
    try {
      final payment = await PaymentService.pay();
      paymentId = payment['razorpay_payment_id'] as String?;
      order = await CartStore.instance.placeOrder(payment);
    } catch (e) {
      final message = e is ApiException ? e.message : 'Something went wrong.';
      show(
        paymentId == null
            ? message
            : '$message Payment ID: $paymentId. Do not pay again.',
      );
      return;
    } finally {
      _paying = false;
    }

    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Color(0xFF2E9E6B),
          size: 60,
        ),
        title: const Text("Order placed!"),
        content: Text(
          "Your order ${order.id} was placed successfully.\nPayment ID: $paymentId",
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context); // back to shopping
            },
            child: const Text("Continue Shopping"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushReplacementNamed(context, MyRoutes.ordersRoute);
            },
            child: const Text("View My Orders"),
          ),
        ],
      ),
    );
  }

  // Same blue button style as the login page.
  Widget blueButton(String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 54,
        width: double.infinity,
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
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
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
        width: 32,
        height: 32,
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
            width: 30,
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

  Widget thumb(String url, {int? productId}) {
    return ProductImage(url: url, productId: productId);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_application_1/utils/routes.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  // Same brand colors as the other pages
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color greyText = Color(0xFF667085);

  static const List<String> steps = ["Placed", "Shipped", "Delivered"];
  static const List<String> months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];

  String formatDate(DateTime d) => "${d.day} ${months[d.month - 1]} ${d.year}";

  // Which step of the tracker is reached for each status.
  int stepOf(String status) {
    if (status == "Delivered") return 2;
    if (status == "Shipped") return 1;
    return 0;
  }

  // Shipped after 5 sec, Delivered after 10 sec
  String liveStatus(Order order) {
    final seconds = DateTime.now().difference(order.date).inSeconds;
    if (order.status == "Delivered" || seconds >= 10) return "Delivered";
    if (order.status == "Shipped" || seconds >= 5) return "Shipped";
    return order.status;
  }

  Color statusColor(String status) {
    if (status == "Delivered") return const Color(0xFF2E9E6B);
    if (status == "Shipped") return blue;
    return const Color(0xFFF59E0B);
  }

  @override
  Widget build(BuildContext context) {
    final store = CartStore.instance;

    return Scaffold(
      backgroundColor: navy,
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final orders = store.orders;
          return Column(
            children: [
              // ---------- Gradient header ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [navy, Color(0xFF1D3A8A)],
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
                          "My Orders (${orders.length})",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
              // ---------- Sheet ----------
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
                    child: orders.isEmpty
                        ? emptyOrders(context)
                        : Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: orders.length,
                                separatorBuilder: (context, i) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, i) => StreamBuilder(
                                  stream: Stream.periodic(
                                    const Duration(seconds: 1),
                                  ),
                                  builder: (context, _) =>
                                      orderCard(context, orders[i]),
                                ),
                              ),
                            ),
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

  Widget emptyOrders(BuildContext context) {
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
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 56,
                color: blue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "No orders yet",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Your placed orders will show up here.",
              style: TextStyle(color: greyText),
            ),
            const SizedBox(height: 22),
            blueButton("Start Shopping", () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget orderCard(BuildContext context, Order order) {
    final status = liveStatus(order);
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order id, date and status chip
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order #${order.id}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Placed on ${formatDate(order.date)}",
                      style: const TextStyle(color: greyText, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          tracker(status),
          const Divider(height: 28),
          // Items
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: thumb(item.product.imageUrl),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Qty ${item.quantity}  x  ${formatPrice(item.product.discountedPrice)}",
                          style: const TextStyle(color: greyText, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatPrice(item.product.discountedPrice * item.quantity),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: navy,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total (${order.itemCount} items)",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                formatPrice(order.total),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: outlineButton(
                  "Track Order",
                  Icons.local_shipping_outlined,
                  () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text("Order #${order.id} is $status")),
                    ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: outlineButton("Reorder", Icons.replay, () {
                  for (final item in order.items) {
                    CartStore.instance.addToCart(
                      item.product,
                      qty: item.quantity,
                    );
                  }
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: const Text("Items added to your cart"),
                        action: SnackBarAction(
                          label: "VIEW CART",
                          textColor: const Color(0xFF38BDF8),
                          onPressed: () =>
                              Navigator.pushNamed(context, MyRoutes.cartRoute),
                        ),
                      ),
                    );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Placed -> Shipped -> Delivered progress line.
  Widget tracker(String status) {
    final current = stepOf(status);
    final color = statusColor(status);
    const grey = Color(0xFFE4E7EC);
    const time = Duration(milliseconds: 700);
    final children = <Widget>[];

    for (var i = 0; i < steps.length; i++) {
      final done = i <= current;
      children.add(
        Column(
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(done), // replays the pop when a step completes
              tween: Tween(begin: done ? 0.3 : 1.0, end: 1.0),
              duration: time,
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? color : grey,
                ),
                child: Icon(
                  done ? Icons.check : Icons.circle,
                  size: done ? 14 : 6,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              steps[i],
              style: TextStyle(
                fontSize: 11,
                fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                color: done ? navy : greyText,
              ),
            ),
          ],
        ),
      );

      if (i < steps.length - 1) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18, left: 4, right: 4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: i < current ? 1.0 : 0.0),
                duration: time,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 3,
                  color: color,
                  backgroundColor: grey,
                ),
              ),
            ),
          ),
        );
      }
    }
    return Row(children: children);
  }

  Widget outlineButton(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: blue, width: 1.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: blue),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: blue,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Widget thumb(String url) {
    return Container(
      color: const Color(0xFFEAF1FF),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stack) =>
            const Center(child: Icon(Icons.devices, color: blue)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/models/app_notification.dart';
import 'package:flutter_application_1/utils/notification_store.dart';
import 'package:flutter_application_1/utils/routes.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  Color get navy => FestivalThemeManager.instance.currentTheme.primaryDark;
  Color get blue => FestivalThemeManager.instance.currentTheme.accent;
  static const Color greyText = Color(0xFF667085);
  Color get pageBg => FestivalThemeManager.instance.currentTheme.pageBg;

  String _selectedCategory = 'all';

  static const List<({String id, String label, IconData icon})> _categories = [
    (id: 'all', label: 'All', icon: Icons.notifications_none_rounded),
    (id: 'orders', label: 'Orders', icon: Icons.local_shipping_outlined),
    (id: 'offers', label: 'Offers', icon: Icons.local_offer_outlined),
    (id: 'payments', label: 'Payments', icon: Icons.payment_outlined),
    (id: 'products', label: 'Products', icon: Icons.devices_outlined),
    (id: 'support', label: 'Support', icon: Icons.support_agent_outlined),
    (id: 'account', label: 'Account', icon: Icons.security_outlined),
  ];

  @override
  void initState() {
    super.initState();
    NotificationStore.instance.loadFromServer(
      silent: NotificationStore.instance.items.isNotEmpty,
    );
  }

  ({IconData icon, Color color, String label}) _styleFor(AppNotification n) {
    switch (n.type) {
      // 1. Order notifications
      case 'order_placed':
        return (
          icon: Icons.shopping_bag_outlined,
          color: blue,
          label: 'Order Update',
        );
      case 'order_confirmed':
        return (
          icon: Icons.check_circle_outline,
          color: const Color(0xFF0EA5E9),
          label: 'Order Update',
        );
      case 'order_shipped':
        return (
          icon: Icons.local_shipping_outlined,
          color: const Color(0xFFF59E0B),
          label: 'Order Update',
        );
      case 'out_for_delivery':
        return (
          icon: Icons.delivery_dining_outlined,
          color: const Color(0xFFEA580C),
          label: 'Out for Delivery',
        );
      case 'order_delivered':
        return (
          icon: Icons.inventory_2_outlined,
          color: const Color(0xFF2E9E6B),
          label: 'Delivered',
        );
      case 'order_cancelled':
        return (
          icon: Icons.cancel_outlined,
          color: const Color(0xFFEF4444),
          label: 'Cancelled',
        );

      // 2. Offers and promotions
      case 'special_discount':
      case 'discount_offer':
        return (
          icon: Icons.percent_rounded,
          color: const Color(0xFF7C3AED),
          label: 'Special Discount',
        );
      case 'festival_sale':
      case 'festival_offer':
        return (
          icon: Icons.celebration_outlined,
          color: const Color(0xFFEA580C),
          label: 'Festival Sale',
        );
      case 'coupon_code':
        return (
          icon: Icons.confirmation_number_outlined,
          color: const Color(0xFFDB2777),
          label: 'Coupon Code',
        );
      case 'limited_time_offer':
        return (
          icon: Icons.timer_outlined,
          color: const Color(0xFFE11D48),
          label: 'Limited Offer',
        );

      // 3. Payment notifications
      case 'payment_successful':
        return (
          icon: Icons.verified_outlined,
          color: const Color(0xFF2E9E6B),
          label: 'Payment',
        );
      case 'payment_failed':
        return (
          icon: Icons.error_outline_rounded,
          color: const Color(0xFFEF4444),
          label: 'Payment Failed',
        );
      case 'refund_initiated':
        return (
          icon: Icons.currency_exchange_rounded,
          color: const Color(0xFFF59E0B),
          label: 'Refund Initiated',
        );
      case 'refund_completed':
        return (
          icon: Icons.account_balance_wallet_outlined,
          color: const Color(0xFF2E9E6B),
          label: 'Refund Completed',
        );

      // 4. Product notifications
      case 'back_in_stock':
        return (
          icon: Icons.inventory_outlined,
          color: const Color(0xFF0284C7),
          label: 'Back in Stock',
        );
      case 'wishlist_discount':
        return (
          icon: Icons.favorite_border_rounded,
          color: const Color(0xFFE11D48),
          label: 'Wishlist Deal',
        );
      case 'new_product':
        return (
          icon: Icons.new_releases_outlined,
          color: blue,
          label: 'New Product',
        );

      // 5. Support notifications
      case 'ticket_updated':
        return (
          icon: Icons.confirmation_num_outlined,
          color: const Color(0xFF0EA5E9),
          label: 'Support Ticket',
        );
      case 'support_replied':
        return (
          icon: Icons.support_agent_outlined,
          color: blue,
          label: 'Support Reply',
        );
      case 'complaint_resolved':
        return (
          icon: Icons.task_alt_outlined,
          color: const Color(0xFF2E9E6B),
          label: 'Resolved',
        );

      // 6. Account notifications
      case 'welcome':
        return (
          icon: Icons.waving_hand_outlined,
          color: blue,
          label: 'Welcome',
        );
      case 'password_changed':
        return (
          icon: Icons.lock_reset_outlined,
          color: const Color(0xFF0F766E),
          label: 'Security',
        );
      case 'login_alert':
        return (
          icon: Icons.shield_outlined,
          color: const Color(0xFFD97706),
          label: 'Login Alert',
        );
      case 'profile_updated':
        return (
          icon: Icons.person_outline_rounded,
          color: navy,
          label: 'Account',
        );

      default:
        return switch (n.category) {
          'orders' => (
            icon: Icons.local_shipping_outlined,
            color: blue,
            label: 'Order Update',
          ),
          'payments' => (
            icon: Icons.payment_outlined,
            color: const Color(0xFF2E9E6B),
            label: 'Payment',
          ),
          'products' => (
            icon: Icons.devices_outlined,
            color: const Color(0xFF0284C7),
            label: 'Product',
          ),
          'support' => (
            icon: Icons.support_agent_outlined,
            color: blue,
            label: 'Support',
          ),
          'account' => (
            icon: Icons.security_outlined,
            color: navy,
            label: 'Account',
          ),
          _ => (
            icon: Icons.local_offer_outlined,
            color: const Color(0xFF7C3AED),
            label: 'Offer',
          ),
        };
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  Future<void> _onTapNotification(AppNotification n) async {
    await NotificationStore.instance.markAsRead(n.id);
    if (!mounted) return;

    final route = n.actionRoute;
    if (route == MyRoutes.ordersRoute) {
      Navigator.pushNamed(context, MyRoutes.ordersRoute);
    } else if (route == MyRoutes.cartRoute) {
      Navigator.pushNamed(context, MyRoutes.cartRoute);
    } else if (route == MyRoutes.profileRoute) {
      Navigator.pushNamed(context, MyRoutes.profileRoute);
    } else if (route == MyRoutes.homeRoute) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = NotificationStore.instance;

    return Scaffold(
      backgroundColor: navy,
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = store.byCategory(_selectedCategory);
          final unread = store.unreadCount;

          return Column(
            children: [
              // ---------- Gradient header ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: FestivalThemeManager.instance.currentTheme.headerGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Notifications',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (unread > 0)
                                Text(
                                  '$unread unread',
                                  style: const TextStyle(
                                    color: Color(0xFF93C5FD),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: unread > 0 ? store.markAllAsRead : null,
                          child: Text(
                            'Mark all read',
                            style: TextStyle(
                              color: unread > 0
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.4),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- Body ----------
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: pageBg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Category filter pills
                      SizedBox(
                        height: 64,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            final selected = _selectedCategory == cat.id;
                            final count = cat.id == 'all'
                                ? store.unreadCount
                                : store.unreadCountFor(cat.id);

                            return ChoiceChip(
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat.id),
                              avatar: Icon(
                                cat.icon,
                                size: 16,
                                color: selected ? Colors.white : navy,
                              ),
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(cat.label),
                                  if (count > 0) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? Colors.white.withValues(
                                                alpha: 0.22,
                                              )
                                            : blue.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: selected ? Colors.white : blue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              selectedColor: blue,
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : navy,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? blue
                                    : const Color(0xFFE4E7EC),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              showCheckmark: false,
                            );
                          },
                        ),
                      ),

                      // Notification list
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () => store.loadFromServer(silent: true),
                          color: blue,
                          child: _buildContent(store, items),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(NotificationStore store, List<AppNotification> items) {
    if (store.isLoading && store.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (store.error != null && store.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 90),
          Icon(Icons.cloud_off_outlined, size: 56, color: greyText),
          const SizedBox(height: 12),
          Center(
            child: Text(
              store.error!,
              style: const TextStyle(color: greyText, fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: () => store.loadFromServer(),
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 96),
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: blue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 38,
              color: blue,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'No notifications yet',
              style: TextStyle(
                color: navy,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 36),
            child: Text(
              'Order updates, special offers, and account security alerts will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: greyText, fontSize: 13.5, height: 1.4),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final n = items[index];
        final style = _styleFor(n);

        return Dismissible(
          key: ValueKey('notif_${n.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => store.dismiss(n.id),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          child: Material(
            color: n.isRead ? Colors.white : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _onTapNotification(n),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: n.isRead
                        ? const Color(0xFFE4E7EC)
                        : blue.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: style.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(style.icon, color: style.color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: style.color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  style.label,
                                  style: TextStyle(
                                    color: style.color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatTime(n.createdAt),
                                style: const TextStyle(
                                  color: greyText,
                                  fontSize: 11.5,
                                ),
                              ),
                              if (!n.isRead) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: blue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            n.title,
                            style: TextStyle(
                              color: navy,
                              fontSize: 14.5,
                              fontWeight: n.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            n.body,
                            style: const TextStyle(
                              color: greyText,
                              fontSize: 13,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

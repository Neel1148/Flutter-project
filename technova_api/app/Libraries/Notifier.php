<?php

namespace App\Libraries;

/**
 * Helper for creating in-app notifications in the `notifications` table.
 * All methods are fail-safe so notification errors never break core flows.
 *
 * Categories: orders | offers | payments | products | support | account
 */
class Notifier
{
    public static function send(
        ?int $userId,
        string $category,
        string $type,
        string $title,
        string $body,
        ?string $actionRoute = null,
        array $meta = []
    ): void {
        try {
            db_connect()->table('notifications')->insert([
                'user_id'      => $userId,
                'category'     => $category,
                'type'         => $type,
                'title'        => $title,
                'body'         => $body,
                'action_route' => $actionRoute,
                'meta_json'    => $meta ? json_encode($meta) : null,
                'is_read'      => 0,
                'created_at'   => date('Y-m-d H:i:s'),
            ]);
        } catch (\Throwable $e) {
            log_message('error', 'Notifier::send failed: ' . $e->getMessage());
        }
    }

    // ---------------- 1. Order notifications ----------------
    public static function orderPlaced(int $userId, string $orderNo, float $total): void
    {
        $formatted = number_format($total, 0);
        self::send(
            $userId,
            'orders',
            'order_placed',
            'Order placed successfully.',
            "Your order {$orderNo} for ₹{$formatted} has been placed.",
            '/orders',
            ['order_no' => $orderNo, 'total' => $total]
        );
    }

    public static function orderConfirmed(int $userId, string $orderNo): void
    {
        self::send(
            $userId,
            'orders',
            'order_confirmed',
            'Order confirmed.',
            "Order {$orderNo} is confirmed and being prepared for dispatch.",
            '/orders',
            ['order_no' => $orderNo]
        );
    }

    public static function orderShipped(int $userId, string $orderNo): void
    {
        self::send(
            $userId,
            'orders',
            'order_shipped',
            'Order shipped.',
            "Great news! Order {$orderNo} has been shipped and is on the way.",
            '/orders',
            ['order_no' => $orderNo]
        );
    }

    public static function outForDelivery(int $userId, string $orderNo): void
    {
        self::send(
            $userId,
            'orders',
            'out_for_delivery',
            'Out for delivery.',
            "Order {$orderNo} is out for delivery and will arrive soon.",
            '/orders',
            ['order_no' => $orderNo]
        );
    }

    public static function orderDelivered(int $userId, string $orderNo): void
    {
        self::send(
            $userId,
            'orders',
            'order_delivered',
            'Order delivered.',
            "Order {$orderNo} has been delivered. Thank you for shopping with TechNova!",
            '/orders',
            ['order_no' => $orderNo]
        );
    }

    public static function orderCancelled(int $userId, string $orderNo): void
    {
        self::send(
            $userId,
            'orders',
            'order_cancelled',
            'Order cancelled.',
            "Order {$orderNo} has been cancelled.",
            '/orders',
            ['order_no' => $orderNo]
        );
    }

    // ---------------- 3. Payment notifications ----------------
    public static function paymentSuccessful(int $userId, string $orderNo, float $amount): void
    {
        $formatted = number_format($amount, 0);
        self::send(
            $userId,
            'payments',
            'payment_successful',
            'Payment successful.',
            "Your payment of ₹{$formatted} for order {$orderNo} was completed.",
            '/orders',
            ['order_no' => $orderNo, 'amount' => $amount]
        );
    }

    public static function paymentFailed(int $userId, string $reference = ''): void
    {
        $refText = $reference !== '' ? " (Ref: {$reference})" : '';
        self::send(
            $userId,
            'payments',
            'payment_failed',
            'Payment failed.',
            "We couldn't verify your payment{$refText}. Please try again.",
            '/cart'
        );
    }

    public static function refundInitiated(int $userId, string $orderNo, float $amount): void
    {
        $formatted = number_format($amount, 0);
        self::send(
            $userId,
            'payments',
            'refund_initiated',
            'Refund initiated.',
            "A refund of ₹{$formatted} for order {$orderNo} has been initiated.",
            '/orders',
            ['order_no' => $orderNo, 'amount' => $amount]
        );
    }

    public static function refundCompleted(int $userId, string $orderNo, float $amount): void
    {
        $formatted = number_format($amount, 0);
        self::send(
            $userId,
            'payments',
            'refund_completed',
            'Refund completed.',
            "Your refund of ₹{$formatted} for order {$orderNo} has been credited.",
            '/orders',
            ['order_no' => $orderNo, 'amount' => $amount]
        );
    }

    // ---------------- 4. Product notifications ----------------
    public static function productBackInStock(int $userId, string $productName, int $productId): void
    {
        self::send(
            $userId,
            'products',
            'back_in_stock',
            'Product back in stock.',
            "{$productName} is back in stock. Grab yours before it sells out!",
            '/home',
            ['product_id' => $productId]
        );
    }

    public static function wishlistProductDiscount(int $userId, string $productName, int $discountPercent, int $productId): void
    {
        self::send(
            $userId,
            'products',
            'wishlist_discount',
            'Wishlist product discount.',
            "{$productName} from your wishlist is now {$discountPercent}% off!",
            '/home',
            ['product_id' => $productId, 'discount_percent' => $discountPercent]
        );
    }

    public static function newProductAvailable(int $userId, string $productName, int $productId): void
    {
        self::send(
            $userId,
            'products',
            'new_product',
            'New product available.',
            "Check out {$productName}, now available on TechNova.",
            '/home',
            ['product_id' => $productId]
        );
    }

    // ---------------- 5. Support notifications ----------------
    public static function supportTicketUpdated(int $userId, string $ticketId): void
    {
        self::send(
            $userId,
            'support',
            'ticket_updated',
            'Support ticket updated.',
            "Your support ticket {$ticketId} status has been updated.",
            null,
            ['ticket_id' => $ticketId]
        );
    }

    public static function supportReplied(int $userId, string $ticketId): void
    {
        self::send(
            $userId,
            'support',
            'support_replied',
            'Customer support replied.',
            "Our support team replied to your ticket {$ticketId}.",
            null,
            ['ticket_id' => $ticketId]
        );
    }

    public static function complaintResolved(int $userId, string $ticketId): void
    {
        self::send(
            $userId,
            'support',
            'complaint_resolved',
            'Complaint resolved.',
            "Your complaint {$ticketId} has been marked as resolved.",
            null,
            ['ticket_id' => $ticketId]
        );
    }

    // ---------------- 6. Account notifications ----------------
    public static function welcome(int $userId, string $name = ''): void
    {
        $greeting = $name !== '' ? "Hi {$name}, welcome" : 'Welcome';
        self::send(
            $userId,
            'account',
            'welcome',
            'Welcome to TechNova.',
            "{$greeting} to TechNova! Explore the latest gadgets, deals, and fast delivery.",
            '/home'
        );
    }

    public static function passwordChanged(int $userId): void
    {
        self::send(
            $userId,
            'account',
            'password_changed',
            'Password changed.',
            'Your TechNova account password was updated successfully.',
            '/profile'
        );
    }

    public static function loginAlert(int $userId, string $method = 'email'): void
    {
        $via = $method === 'google' ? 'Google Sign-In' : 'email & password';
        self::send(
            $userId,
            'account',
            'login_alert',
            'New login detected.',
            "A new sign-in to your TechNova account was detected via {$via}.",
            '/profile',
            ['method' => $method]
        );
    }

    public static function profileUpdated(int $userId): void
    {
        self::send(
            $userId,
            'account',
            'profile_updated',
            'Profile updated.',
            'Your TechNova profile details were updated.',
            '/profile'
        );
    }
}

<?php

namespace App\Controllers\Api;

use App\Libraries\Notifier;
use App\Libraries\OrderReceipt;
use App\Libraries\Razorpay;
use App\Models\ProductModel;

class Orders extends BaseApi
{
    /** GET /api/orders  (newest first) */
    public function index()
    {
        $orders = db_connect()->table('orders')
            ->where('user_id', $this->userId())
            ->orderBy('id', 'DESC')
            ->get()->getResultArray();

        return $this->success($this->formatOrders($orders));
    }

    /** POST /api/orders  -> turns the user's cart into an order and empties the cart */
    public function create()
    {
        $db   = db_connect();
        $uid  = $this->userId();
        $in   = $this->input();
        $rzpOrder   = (string) ($in['razorpay_order_id'] ?? '');
        $rzpPayment = (string) ($in['razorpay_payment_id'] ?? '');

        if ($rzpOrder === '' || ! Razorpay::validSignature($rzpOrder, $rzpPayment, (string) ($in['razorpay_signature'] ?? ''))) {
            Notifier::paymentFailed($uid, $rzpOrder);
            return $this->error('Payment could not be verified', 402);
        }

        // Same payment sent again (e.g. a network retry): return the order already made.
        $done = $db->table('orders')->where(['razorpay_order_id' => $rzpOrder, 'user_id' => $uid])->get()->getRowArray();
        if ($done) {
            return $this->success($this->formatOrders([$done])[0], 'Order placed');
        }

        $rows = $db->table('cart_items')->where('user_id', $uid)->get()->getResultArray();

        if (! $rows) {
            return $this->error('Your cart is empty', 400);
        }

        $model    = new ProductModel();
        $products = [];
        foreach ($model->formatMany($model->whereIn('id', array_column($rows, 'product_id'))->findAll()) as $p) {
            $products[$p['id']] = $p;
        }

        $lines = [];
        $orig  = 0.0;
        $total = 0.0;
        foreach ($rows as $r) {
            $p = $products[(int) $r['product_id']] ?? null;
            if (! $p) {
                continue;
            }
            $q       = (int) $r['quantity'];
            $orig   += $p['price'] * $q;
            $total  += $p['discounted_price'] * $q;
            $lines[] = [
                'product_id'       => $p['id'],
                'name'             => $p['name'],
                'image_url'        => $p['image_url'],
                'price'            => $p['price'],
                'discount_percent' => $p['discount_percent'],
                'discounted_price' => $p['discounted_price'],
                'quantity'         => $q,
            ];
        }

        // The amount paid must match the cart as it is now.
        $paid = Razorpay::fetchOrder($rzpOrder);
        if (! $paid
            || (int) $paid['amount'] !== (int) round($total * 100)
            || (int) ($paid['notes']['user_id'] ?? 0) !== $uid) {
            Notifier::paymentFailed($uid, $rzpPayment);
            return $this->error("Payment {$rzpPayment} does not match your cart. Please contact support.", 409);
        }

        $now = date('Y-m-d H:i:s');
        $db->transStart();

        $db->table('orders')->insert([
            'order_no'   => 'TMP' . bin2hex(random_bytes(6)),
            'user_id'    => $uid,
            'status'     => 'Processing',
            'subtotal'   => $orig,
            'discount'   => $orig - $total,
            'total'      => $total,
            'created_at' => $now,
            'updated_at' => $now,
            'razorpay_order_id'   => $rzpOrder,
            'razorpay_payment_id' => $rzpPayment,
        ]);
        $orderId = (int) $db->insertID();
        $db->table('orders')->where('id', $orderId)->update(['order_no' => 'TN' . (10231 + $orderId)]);

        foreach ($lines as &$l) {
            $l['order_id'] = $orderId;
        }
        unset($l);
        $db->table('order_items')->insertBatch($lines);
        $db->table('cart_items')->where('user_id', $uid)->delete();

        $db->transComplete();

        if (! $db->transStatus()) {
            return $this->error('Could not place the order. Please try again.', 500);
        }

        $order = $db->table('orders')->where('id', $orderId)->get()->getRowArray();

        $data = $this->formatOrders([$order])[0];
        OrderReceipt::sendAsync($orderId, $rzpPayment, $rzpOrder);
        Notifier::paymentSuccessful($uid, (string) $order['order_no'], (float) $order['total']);
        Notifier::orderPlaced($uid, (string) $order['order_no'], (float) $order['total']);
        Notifier::orderConfirmed($uid, (string) $order['order_no']);

        return $this->success($data, 'Order placed', 201);
    }

    /** POST /api/orders/(:segment)/status  { status: "Confirmed" | "Shipped" | "Out for Delivery" | "Delivered" | "Cancelled" } */
    public function updateStatus(string $orderNo)
    {
        $status = trim((string) ($this->input()['status'] ?? ''));
        if (! in_array($status, ['Confirmed', 'Shipped', 'Out for Delivery', 'Delivered', 'Cancelled'], true)) {
            return $this->error('Invalid order status', 422);
        }

        $db    = db_connect();
        $uid   = $this->userId();
        $order = $db->table('orders')
            ->where(['order_no' => $orderNo, 'user_id' => $uid])
            ->get()
            ->getRowArray();

        if (! $order) {
            return $this->error('Order not found', 404);
        }

        if ($order['status'] !== $status) {
            $db->table('orders')->where('id', (int) $order['id'])->update([
                'status'     => $status,
                'updated_at' => date('Y-m-d H:i:s'),
            ]);

            if ($status === 'Confirmed') {
                Notifier::orderConfirmed($uid, $orderNo);
            } elseif ($status === 'Shipped') {
                Notifier::orderShipped($uid, $orderNo);
            } elseif ($status === 'Out for Delivery') {
                Notifier::outForDelivery($uid, $orderNo);
            } elseif ($status === 'Delivered') {
                Notifier::orderDelivered($uid, $orderNo);
            } elseif ($status === 'Cancelled') {
                Notifier::orderCancelled($uid, $orderNo);
                Notifier::refundInitiated($uid, $orderNo, (float) $order['total']);
            }
        }

        $updated = $db->table('orders')->where('id', (int) $order['id'])->get()->getRowArray();
        return $this->success($this->formatOrders([$updated])[0], 'Order status updated');
    }

    private function formatOrders(array $orders): array
    {
        if (! $orders) {
            return [];
        }

        $itemRows = db_connect()->table('order_items')
            ->whereIn('order_id', array_column($orders, 'id'))
            ->orderBy('id')
            ->get()->getResultArray();

        $items = [];
        foreach ($itemRows as $i) {
            $items[(int) $i['order_id']][] = [
                'quantity' => (int) $i['quantity'],
                'product'  => [
                    'id'               => (int) $i['product_id'],
                    'name'             => $i['name'],
                    'image_url'        => $i['image_url'],
                    'price'            => (float) $i['price'],
                    'discount_percent' => (int) $i['discount_percent'],
                    'discounted_price' => (float) $i['discounted_price'],
                ],
            ];
        }

        return array_map(static fn ($o) => [
            'id'       => $o['order_no'],
            'date'     => date('c', strtotime($o['created_at'])),
            'status'   => $o['status'],
            'subtotal' => (float) $o['subtotal'],
            'discount' => (float) $o['discount'],
            'total'    => (float) $o['total'],
            'items'    => $items[(int) $o['id']] ?? [],
        ], $orders);
    }
}

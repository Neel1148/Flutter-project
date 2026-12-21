<?php

namespace App\Controllers\Api;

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

        return $this->success($this->formatOrders([$order])[0], 'Order placed', 201);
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

<?php

namespace App\Controllers\Api;

use App\Libraries\Razorpay;
use App\Models\ProductModel;

class Payments extends BaseApi
{
    /** POST /api/payments/create  -> Razorpay order for the current cart */
    public function create()
    {
        if (! Razorpay::isConfigured()) {
            return $this->error(
                'Razorpay is not configured. Set RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET in technova_api/.env.',
                500
            );
        }

        $rows = db_connect()->table('cart_items')->where('user_id', $this->userId())->get()->getResultArray();
        if (! $rows) {
            return $this->error('Your cart is empty', 400);
        }

        $model    = new ProductModel();
        $products = array_column(
            $model->formatMany($model->whereIn('id', array_column($rows, 'product_id'))->findAll()),
            null,
            'id'
        );

        $total = 0.0;
        foreach ($rows as $r) {
            $total += ($products[(int) $r['product_id']]['discounted_price'] ?? 0) * (int) $r['quantity'];
        }

        $paise = (int) round($total * 100);
        if ($paise < 100) {
            return $this->error('Minimum payable amount is INR 1.00', 422);
        }

        $order = Razorpay::createOrder($paise, $this->userId());
        if (! $order) {
            return $this->error('Could not start the payment', 502);
        }

        return $this->success([
            'key_id'   => Razorpay::keyId(),
            'order_id' => $order['id'],
            'amount'   => $order['amount'],
        ]);
    }
}

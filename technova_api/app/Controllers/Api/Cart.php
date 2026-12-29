<?php

namespace App\Controllers\Api;

use App\Models\ProductModel;

class Cart extends BaseApi
{
    /** GET /api/cart */
    public function index()
    {
        return $this->success($this->payload());
    }

    /** POST /api/cart  { product_id, quantity }  -> adds to the existing quantity */
    public function add()
    {
        $data        = $this->input();
        $pid         = (int) ($data['product_id'] ?? 0);
        $qty         = max(1, (int) ($data['quantity'] ?? 1));
        $productData = is_array($data['product'] ?? null) ? $data['product'] : null;

        if (! (new ProductModel())->ensureProductExists($pid, $productData)) {
            return $this->error('Product not found', 404);
        }

        $db       = db_connect();
        $existing = $db->table('cart_items')->where(['user_id' => $this->userId(), 'product_id' => $pid])->get()->getRowArray();

        if ($existing) {
            $db->table('cart_items')->where('id', $existing['id'])->update(['quantity' => (int) $existing['quantity'] + $qty]);
        } else {
            $db->table('cart_items')->insert(['user_id' => $this->userId(), 'product_id' => $pid, 'quantity' => $qty]);
        }

        return $this->success($this->payload(), 'Added to cart');
    }

    /** PUT /api/cart/5  { quantity }  -> sets the quantity (0 or less removes the item) */
    public function update(int $productId)
    {
        $data        = $this->input();
        $qty         = (int) ($data['quantity'] ?? 0);
        $productData = is_array($data['product'] ?? null) ? $data['product'] : null;
        $db          = db_connect();

        if ($qty <= 0) {
            $db->table('cart_items')->where(['user_id' => $this->userId(), 'product_id' => $productId])->delete();
            return $this->success($this->payload(), 'Removed from cart');
        }

        if (! (new ProductModel())->ensureProductExists($productId, $productData)) {
            return $this->error('Product not found', 404);
        }

        $where = ['user_id' => $this->userId(), 'product_id' => $productId];
        if ($db->table('cart_items')->where($where)->countAllResults() > 0) {
            $db->table('cart_items')->where($where)->update(['quantity' => $qty]);
        } else {
            $db->table('cart_items')->insert($where + ['quantity' => $qty]);
        }

        return $this->success($this->payload(), 'Cart updated');
    }

    /** DELETE /api/cart/5 */
    public function remove(int $productId)
    {
        db_connect()->table('cart_items')->where(['user_id' => $this->userId(), 'product_id' => $productId])->delete();

        return $this->success($this->payload(), 'Removed from cart');
    }

    /** DELETE /api/cart */
    public function clear()
    {
        db_connect()->table('cart_items')->where('user_id', $this->userId())->delete();

        return $this->success($this->payload(), 'Cart cleared');
    }

    private function payload(): array
    {
        $rows = db_connect()->table('cart_items')->where('user_id', $this->userId())->orderBy('id')->get()->getResultArray();

        $products = [];
        if ($rows) {
            $model = new ProductModel();
            foreach ($model->formatMany($model->whereIn('id', array_column($rows, 'product_id'))->findAll()) as $p) {
                $products[$p['id']] = $p;
            }
        }

        $items = [];
        $count = 0;
        $total = 0.0;
        $orig  = 0.0;
        foreach ($rows as $r) {
            $p = $products[(int) $r['product_id']] ?? null;
            if (! $p) {
                continue;
            }
            $q       = (int) $r['quantity'];
            $items[] = ['product' => $p, 'quantity' => $q];
            $count  += $q;
            $total  += $p['discounted_price'] * $q;
            $orig   += $p['price'] * $q;
        }

        return [
            'items'          => $items,
            'count'          => $count,
            'original_total' => $orig,
            'total'          => $total,
            'savings'        => $orig - $total,
        ];
    }
}

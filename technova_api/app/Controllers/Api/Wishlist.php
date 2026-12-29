<?php

namespace App\Controllers\Api;

use App\Libraries\Notifier;
use App\Models\ProductModel;

class Wishlist extends BaseApi
{
    /** GET /api/wishlist  -> { ids: [..], products: [..] } */
    public function index()
    {
        $ids = array_map('intval', array_column(
            db_connect()->table('wishlist')->where('user_id', $this->userId())->get()->getResultArray(),
            'product_id'
        ));

        $model = new ProductModel();

        return $this->success([
            'ids'      => $ids,
            'products' => $ids ? $model->formatMany($model->whereIn('id', $ids)->findAll()) : [],
        ]);
    }

    /** POST /api/wishlist/5  -> adds if missing, removes if present */
    public function toggle(int $productId)
    {
        $data        = $this->input();
        $productData = is_array($data['product'] ?? null) ? $data['product'] : null;
        $product     = (new ProductModel())->ensureProductExists($productId, $productData);
        if (! $product) {
            return $this->error('Product not found', 404);
        }

        $table = db_connect()->table('wishlist');
        $where = ['user_id' => $this->userId(), 'product_id' => $productId];

        if ($table->where($where)->countAllResults() > 0) {
            db_connect()->table('wishlist')->where($where)->delete();
            $wishlisted = false;
        } else {
            db_connect()->table('wishlist')->insert($where);
            $wishlisted = true;
            if ((int) ($product['discount_percent'] ?? 0) > 0) {
                Notifier::wishlistProductDiscount(
                    $this->userId(),
                    (string) $product['name'],
                    (int) $product['discount_percent'],
                    $productId
                );
            }
        }

        return $this->success(['wishlisted' => $wishlisted]);
    }
}

<?php

namespace App\Controllers\Api;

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
        if (! (new ProductModel())->find($productId)) {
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
        }

        return $this->success(['wishlisted' => $wishlisted]);
    }
}

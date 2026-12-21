<?php

namespace App\Controllers\Api;

use App\Models\CategoryModel;
use App\Models\ProductModel;

class Catalog extends BaseApi
{
    /** GET /api/categories */
    public function categories()
    {
        $rows = (new CategoryModel())->orderBy('sort_order')->orderBy('id')->findAll();

        return $this->success(array_map(static fn ($c) => [
            'id'    => (int) $c['id'],
            'name'  => $c['name'],
            'icon'  => $c['icon'],
            'color' => $c['color'],
        ], $rows));
    }

    /**
     * GET /api/products
     * Optional query params: category, q (search), featured=1, best_seller=1, offers=1
     */
    public function products()
    {
        $model = new ProductModel();
        $get   = $this->request->getGet();

        if (! empty($get['category'])) {
            $model->where('category', $get['category']);
        }
        if (! empty($get['q'])) {
            $model->groupStart()
                ->like('name', $get['q'])
                ->orLike('brand', $get['q'])
                ->orLike('category', $get['q'])
                ->groupEnd();
        }
        if (! empty($get['featured'])) {
            $model->where('is_featured', 1);
        }
        if (! empty($get['best_seller'])) {
            $model->where('is_best_seller', 1);
        }
        if (! empty($get['offers'])) {
            $model->where('discount_percent >', 0);
        }

        return $this->success($model->formatMany($model->orderBy('id')->findAll()));
    }

    /** GET /api/products/5 */
    public function product(int $id)
    {
        $model = new ProductModel();
        $row   = $model->find($id);

        return $row ? $this->success($model->formatOne($row)) : $this->error('Product not found', 404);
    }
}

<?php

namespace App\Models;

use CodeIgniter\Model;

class ProductModel extends Model
{
    protected $table         = 'products';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = [
        'name', 'brand', 'category', 'price', 'discount_percent', 'rating', 'reviews',
        'image_url', 'description', 'is_featured', 'is_best_seller',
    ];

    /** Converts DB rows into the JSON shape the Flutter app expects (with colors). */
    public function formatMany(array $rows): array
    {
        if (! $rows) {
            return [];
        }

        $colorRows = $this->db->table('product_colors')
            ->whereIn('product_id', array_column($rows, 'id'))
            ->orderBy('id')
            ->get()->getResultArray();

        $colors = [];
        foreach ($colorRows as $c) {
            $colors[(int) $c['product_id']][] = ['name' => $c['name'], 'hex' => $c['hex']];
        }

        return array_map(static function (array $r) use ($colors) {
            $price    = (float) $r['price'];
            $discount = (int) $r['discount_percent'];

            return [
                'id'               => (int) $r['id'],
                'name'             => $r['name'],
                'brand'            => $r['brand'],
                'category'         => $r['category'],
                'price'            => $price,
                'discount_percent' => $discount,
                'discounted_price' => round($price * (100 - $discount) / 100),
                'rating'           => (float) $r['rating'],
                'reviews'          => (int) $r['reviews'],
                'image_url'        => $r['image_url'],
                'description'      => $r['description'],
                'colors'           => $colors[(int) $r['id']] ?? [],
                'is_featured'      => (bool) $r['is_featured'],
                'is_best_seller'   => (bool) $r['is_best_seller'],
            ];
        }, $rows);
    }

    public function formatOne(array $row): array
    {
        return $this->formatMany([$row])[0];
    }
}

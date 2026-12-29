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

    /**
     * Returns the product row for $productId, inserting it from client-provided
     * catalog data (e.g. DummyJSON) when it is not yet in the local database.
     */
    public function ensureProductExists(int $productId, ?array $productData = null): ?array
    {
        if ($productId <= 0) {
            return null;
        }

        $existing = $this->find($productId);
        if ($existing) {
            return $existing;
        }

        if (! is_array($productData) || trim((string) ($productData['name'] ?? '')) === '') {
            return null;
        }

        $now = date('Y-m-d H:i:s');
        try {
            $this->db->table('products')->insert([
                'id'               => $productId,
                'name'             => mb_substr(trim((string) $productData['name']), 0, 150),
                'brand'            => mb_substr(trim((string) ($productData['brand'] ?? 'TechNova')), 0, 60),
                'category'         => mb_substr(trim((string) ($productData['category'] ?? 'General')), 0, 60),
                'price'            => max(0, (float) ($productData['price'] ?? 0)),
                'discount_percent' => max(0, min(90, (int) ($productData['discount_percent'] ?? 0))),
                'rating'           => max(0, min(5, round((float) ($productData['rating'] ?? 0), 1))),
                'reviews'          => max(0, (int) ($productData['reviews'] ?? 0)),
                'image_url'        => (string) ($productData['image_url'] ?? ''),
                'description'      => (string) ($productData['description'] ?? ''),
                'is_featured'      => ! empty($productData['is_featured']) ? 1 : 0,
                'is_best_seller'   => ! empty($productData['is_best_seller']) ? 1 : 0,
                'created_at'       => $now,
                'updated_at'       => $now,
            ]);
        } catch (\Throwable $e) {
            // Ignore duplicate key race and re-fetch below.
        }

        return $this->find($productId);
    }
}

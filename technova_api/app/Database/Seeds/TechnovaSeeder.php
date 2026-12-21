<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

/**
 * Same catalog as lib/data/product_data.dart.  Run:  php spark db:seed TechnovaSeeder
 * (Safe to run again - it resets categories, products and colors.)
 */
class TechnovaSeeder extends Seeder
{
    public function run()
    {
        $this->db->disableForeignKeyChecks();
        foreach (['product_colors', 'products', 'categories'] as $t) {
            $this->db->table($t)->truncate();
        }
        $this->db->enableForeignKeyChecks();

        // ---------- categories ----------
        $this->db->table('categories')->insertBatch([
            ['name' => 'Phones',      'icon' => 'smartphone',     'color' => '#2563EB', 'sort_order' => 1],
            ['name' => 'Laptops',     'icon' => 'laptop_mac',     'color' => '#7C5CFF', 'sort_order' => 2],
            ['name' => 'Audio',       'icon' => 'headphones',     'color' => '#0EA5E9', 'sort_order' => 3],
            ['name' => 'Watches',     'icon' => 'watch',          'color' => '#10B981', 'sort_order' => 4],
            ['name' => 'Gaming',      'icon' => 'sports_esports', 'color' => '#F59E0B', 'sort_order' => 5],
            ['name' => 'Accessories', 'icon' => 'cable',          'color' => '#EC4899', 'sort_order' => 6],
        ]);

        // ---------- products (ids 1..10 match the Flutter sample data) ----------
        $u = 'https://images.unsplash.com/';
        $products = [
            [1, 'iPhone 16 Pro', 'Apple', 'Phones', 119900, 8, 4.8, 1240, $u . 'photo-1592750475338-74b7b21085ab?w=600',
                'Aerospace-grade titanium design, A18 Pro chip, 48MP Fusion camera system, and all-day battery life.',
                [['Desert Titanium', '#C5A880'], ['Black Titanium', '#1F2937'], ['Natural Titanium', '#9CA3AF']], 1, 1],
            [2, 'Galaxy S25 Ultra', 'Samsung', 'Phones', 129999, 12, 4.7, 980, $u . 'photo-1610945265064-0e34e5519bbf?w=600',
                'Pro-grade 200MP camera, integrated S Pen, Dynamic AMOLED 2X display, and Galaxy AI tools.',
                [['Titanium Gray', '#6B7280'], ['Titanium Blue', '#2563EB'], ['Titanium Black', '#111827']], 1, 0],
            [3, 'MacBook Air M3', 'Apple', 'Laptops', 114900, 10, 4.9, 865, $u . 'photo-1517336714731-489689fd1ca8?w=600',
                'Supercharged by the M3 chip with a 13.6-inch Liquid Retina display, fanless silent design, and up to 18 hours of battery.',
                [['Midnight', '#1E293B'], ['Starlight', '#E5DFD3'], ['Space Gray', '#64748B']], 1, 1],
            [4, 'ROG Zephyrus G16', 'ASUS', 'Laptops', 169990, 15, 4.7, 410, $u . 'photo-1593642632559-0c6d3fc62b89?w=600',
                'Ultra-slim OLED gaming laptop powered by RTX graphics, high-refresh display, and precision CNC aluminum chassis.',
                [['Eclipse Gray', '#374151'], ['Platinum White', '#E5E7EB']], 0, 1],
            [5, 'WH-1000XM5 ANC', 'Sony', 'Audio', 34990, 25, 4.8, 2150, $u . 'photo-1505740420928-5e560c06d30e?w=600',
                'Industry-leading noise cancellation with 8 microphones, crystal-clear hands-free calling, and 30-hour battery.',
                [['Matte Black', '#111827'], ['Silver', '#D1D5DB'], ['Midnight Blue', '#1E3A8A']], 1, 1],
            [6, 'AirPods Pro 2', 'Apple', 'Audio', 24900, 16, 4.8, 3120, $u . 'photo-1600294037681-c80b4cb5b434?w=600',
                'H2 chip audio processing, Adaptive Transparency, Personalized Spatial Audio, and MagSafe USB-C charging case.',
                [['White', '#F9FAFB']], 0, 1],
            [7, 'Watch Series 10', 'Apple', 'Watches', 46900, 10, 4.6, 640, $u . 'photo-1546868871-7041f2a55e12?w=600',
                'Thinnest Apple Watch ever with a wide-angle OLED display, sleep & workout tracking, and fast charging.',
                [['Jet Black', '#0F172A'], ['Rose Gold', '#E0AFA0'], ['Silver', '#D1D5DB']], 1, 0],
            [8, 'DualSense Wireless', 'Sony', 'Gaming', 6390, 20, 4.7, 1580, $u . 'photo-1606144042614-b2417e99c4e3?w=600',
                'Immersive haptic feedback, adaptive triggers, built-in microphone, and ergonomic two-tone design.',
                [['Cosmic White', '#F3F4F6'], ['Midnight Black', '#1F2937'], ['Cobalt Blue', '#2563EB']], 0, 1],
            [9, 'Keychron K2 Pro', 'Keychron', 'Gaming', 9499, 30, 4.7, 530, $u . 'photo-1587829741301-dc798b83add3?w=600',
                '75% wireless mechanical keyboard with QMK/VIA support, hot-swappable switches, and PBT keycaps.',
                [['Carbon Black', '#1F2937'], ['Retro Gray', '#9CA3AF']], 0, 0],
            [10, '65W GaN Fast Charger', 'Anker', 'Accessories', 3999, 40, 4.6, 890, $u . 'photo-1583863788434-e58a36330cf0?w=600',
                'Compact 3-port USB-C GaN charger capable of fast-charging laptops, tablets, and phones simultaneously.',
                [['Graphite', '#374151'], ['Frost White', '#F9FAFB']], 0, 0],
        ];

        $now = date('Y-m-d H:i:s');
        foreach ($products as [$id, $name, $brand, $cat, $price, $disc, $rating, $reviews, $img, $desc, $colors, $featured, $best]) {
            $this->db->table('products')->insert([
                'id' => $id, 'name' => $name, 'brand' => $brand, 'category' => $cat,
                'price' => $price, 'discount_percent' => $disc, 'rating' => $rating, 'reviews' => $reviews,
                'image_url' => $img, 'description' => $desc,
                'is_featured' => $featured, 'is_best_seller' => $best,
                'created_at' => $now, 'updated_at' => $now,
            ]);
            foreach ($colors as [$cName, $hex]) {
                $this->db->table('product_colors')->insert(['product_id' => $id, 'name' => $cName, 'hex' => $hex]);
            }
        }
    }
}

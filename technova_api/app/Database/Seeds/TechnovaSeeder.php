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
            [11, 'Pixel 9 Pro', 'Google', 'Phones', 99999, 10, 4.7, 720, $u . 'photo-1598327105666-5b89351aff97?w=600',
                'Tensor G4 chip, triple pro camera with Super Res Zoom, Super Actua LTPO OLED display, and Gemini AI built in.',
                [['Obsidian', '#1F2937'], ['Hazel', '#6B7280'], ['Porcelain', '#F3F4F6']], 1, 0],
            [12, 'OnePlus 13', 'OnePlus', 'Phones', 69999, 14, 4.6, 615, $u . 'photo-1511707171634-5f897ff02aa9?w=600',
                'Snapdragon flagship performance, 100W SuperVOOC fast charging, Hasselblad tuned triple camera, and 120Hz AMOLED.',
                [['Midnight Ocean', '#1E3A8A'], ['Arctic Dawn', '#E5E7EB']], 0, 1],
            [13, 'ThinkPad X1 Carbon', 'Lenovo', 'Laptops', 149900, 12, 4.8, 510, $u . 'photo-1588872657578-7efd1f1555ed?w=600',
                'Ultralight carbon-fiber business laptop with 14-inch anti-glare display, legendary keyboard, and all-day battery.',
                [['Deep Black', '#111827']], 1, 0],
            [14, 'JBL Flip 6 Speaker', 'JBL', 'Audio', 11999, 25, 4.7, 1890, $u . 'photo-1608043152269-423dbba4e7e1?w=600',
                'Portable IP67 waterproof Bluetooth speaker with 2-way speaker system, punchy bass, and 12 hours of playtime.',
                [['Squad Black', '#1F2937'], ['Ocean Blue', '#2563EB'], ['Fiery Red', '#DC2626']], 0, 1],
            [15, 'Galaxy Watch 7', 'Samsung', 'Watches', 29999, 15, 4.6, 495, $u . 'photo-1579586337278-3befd40fd17a?w=600',
                'Sapphire crystal glass, dual-frequency GPS, BioActive health sensor, and Galaxy AI wellness insights.',
                [['Green', '#065F46'], ['Cream', '#E5DFD3']], 0, 0],
            [16, 'Garmin Fenix 8', 'Garmin', 'Watches', 89990, 8, 4.9, 320, $u . 'photo-1508685096489-7aacd43bd3b1?w=600',
                'Rugged multisport GPS smartwatch with titanium bezel, built-in LED flashlight, offline topo maps, and 16-day battery.',
                [['Carbon Gray', '#374151'], ['Solar Orange', '#F59E0B']], 1, 0],
            [17, 'Logitech G Pro X Mouse', 'Logitech', 'Gaming', 12995, 22, 4.8, 1120, $u . 'photo-1527814050087-3793815479db?w=600',
                'Ultra-lightweight 60g wireless esports mouse with HERO 2 32K sensor, LIGHTSPEED wireless, and zero-additive PTFE feet.',
                [['Black', '#111827'], ['White', '#F9FAFB'], ['Magenta', '#DB2777']], 0, 1],
            [18, 'MagSafe 10000mAh PowerBank', 'Belkin', 'Accessories', 5499, 30, 4.5, 740, $u . 'photo-1609091839311-d5365f9ff1c5?w=600',
                '15W Qi2 magnetic wireless power bank with foldable kickstand and 20W USB-C PD fast-charging port.',
                [['Space Black', '#1F2937'], ['Cloud White', '#F3F4F6']], 0, 0],
            [19, 'Xiaomi 15 Ultra', 'Xiaomi', 'Phones', 109999, 10, 4.7, 430, $u . 'photo-1580910051074-3eb694886505?w=600',
                'Leica quad-camera flagship with 200MP periscope telephoto, Snapdragon 8 Elite, and 90W HyperCharge.',
                [['Classic Black', '#111827'], ['Silver Chrome', '#D1D5DB']], 1, 0],
            [20, 'Dell XPS 14', 'Dell', 'Laptops', 159990, 12, 4.7, 390, $u . 'photo-1496181133206-80ce9b88a853?w=600',
                'CNC machined aluminum ultrabook with 3.2K OLED InfinityEdge touch display and Intel Core Ultra performance.',
                [['Platinum', '#E5E7EB'], ['Graphite', '#374151']], 1, 0],
            [21, 'HP Spectre x360', 'HP', 'Laptops', 139990, 15, 4.6, 520, $u . 'photo-1525547719571-a2d4ac8945e2?w=600',
                '2-in-1 convertible laptop with 2.8K OLED touchscreen, rechargeable tilt pen, and Bang & Olufsen quad speakers.',
                [['Nightfall Black', '#0F172A'], ['Slate Blue', '#334155']], 0, 1],
            [22, 'Bose QuietComfort Ultra', 'Bose', 'Audio', 35900, 18, 4.8, 1410, $u . 'photo-1546435770-a3e426bf472b?w=600',
                'World-class spatialized audio and custom-tuned noise cancellation with plush leatherette ear cushions.',
                [['Black', '#111827'], ['White Smoke', '#E5E7EB'], ['Sandstone', '#D6C7B2']], 1, 0],
            [23, 'Nothing Ear (a)', 'Nothing', 'Audio', 7999, 25, 4.5, 940, $u . 'photo-1590658268037-6bf12165a8df?w=600',
                'Iconic transparent design with 45dB smart active noise cancellation, Hi-Res LDAC audio, and 42.5-hour battery.',
                [['Yellow', '#FACC15'], ['Black', '#1F2937'], ['White', '#F9FAFB']], 0, 1],
            [24, 'Amazfit GTR 4', 'Amazfit', 'Watches', 16999, 20, 4.5, 670, $u . 'photo-1523275335684-37898b6baf30?w=600',
                '1.43-inch AMOLED smartwatch with dual-band GPS, Bluetooth calling, 150+ sports modes, and 14-day battery.',
                [['Superspeed Black', '#111827'], ['Racetrack Grey', '#6B7280']], 0, 0],
            [25, 'Razer BlackShark V2 Pro', 'Razer', 'Gaming', 18999, 16, 4.7, 830, $u . 'photo-1618366712010-f4ae9c647dcb?w=600',
                'Pro-grade wireless esports headset with TriForce Titanium 50mm drivers, HyperClear super wideband mic, and 70-hour battery.',
                [['Black', '#111827'], ['White', '#F9FAFB']], 0, 1],
            [26, 'SanDisk Extreme 1TB SSD', 'SanDisk', 'Accessories', 10999, 28, 4.8, 2340, $u . 'photo-1597872200969-2b65d56bd16b?w=600',
                'Rugged IP65 water- and dust-resistant portable NVMe SSD delivering up to 1050MB/s read speeds over USB-C.',
                [['Monterey', '#1F2937'], ['Sky Blue', '#0EA5E9']], 0, 0],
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

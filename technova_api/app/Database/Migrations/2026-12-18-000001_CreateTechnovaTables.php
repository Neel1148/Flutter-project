<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class CreateTechnovaTables extends Migration
{
    private function pk(): array
    {
        return ['type' => 'INT', 'constraint' => 10, 'unsigned' => true, 'auto_increment' => true];
    }

    private function fk(): array
    {
        return ['type' => 'INT', 'constraint' => 10, 'unsigned' => true];
    }

    public function up()
    {
        // ---------- users ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'name'       => ['type' => 'VARCHAR', 'constraint' => 100],
            'email'      => ['type' => 'VARCHAR', 'constraint' => 150],
            'phone'      => ['type' => 'VARCHAR', 'constraint' => 15, 'null' => true],
            'password'   => ['type' => 'VARCHAR', 'constraint' => 255, 'null' => true], // null for Google users
            'address'    => ['type' => 'VARCHAR', 'constraint' => 255, 'null' => true],
            'photo'      => ['type' => 'VARCHAR', 'constraint' => 500, 'null' => true],
            'created_at' => ['type' => 'DATETIME', 'null' => true],
            'updated_at' => ['type' => 'DATETIME', 'null' => true],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey('email');
        $this->forge->createTable('users', true);

        // ---------- api_tokens (one row per logged-in device) ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'user_id'    => $this->fk(),
            'token_hash' => ['type' => 'CHAR', 'constraint' => 64],
            'created_at' => ['type' => 'DATETIME', 'null' => true],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey('token_hash');
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('api_tokens', true);

        // ---------- categories ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'name'       => ['type' => 'VARCHAR', 'constraint' => 60],
            'icon'       => ['type' => 'VARCHAR', 'constraint' => 60],   // Flutter icon name, e.g. "smartphone"
            'color'      => ['type' => 'VARCHAR', 'constraint' => 7],    // "#2563EB"
            'sort_order' => ['type' => 'INT', 'constraint' => 5, 'default' => 0],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey('name');
        $this->forge->createTable('categories', true);

        // ---------- products ----------
        $this->forge->addField([
            'id'               => $this->pk(),
            'name'             => ['type' => 'VARCHAR', 'constraint' => 150],
            'brand'            => ['type' => 'VARCHAR', 'constraint' => 60],
            'category'         => ['type' => 'VARCHAR', 'constraint' => 60],
            'price'            => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'discount_percent' => ['type' => 'TINYINT', 'constraint' => 3, 'unsigned' => true, 'default' => 0],
            'rating'           => ['type' => 'DECIMAL', 'constraint' => '2,1', 'default' => 0],
            'reviews'          => ['type' => 'INT', 'constraint' => 10, 'unsigned' => true, 'default' => 0],
            'image_url'        => ['type' => 'TEXT'],
            'description'      => ['type' => 'TEXT'],
            'is_featured'      => ['type' => 'TINYINT', 'constraint' => 1, 'default' => 0],
            'is_best_seller'   => ['type' => 'TINYINT', 'constraint' => 1, 'default' => 0],
            'created_at'       => ['type' => 'DATETIME', 'null' => true],
            'updated_at'       => ['type' => 'DATETIME', 'null' => true],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addKey('category');
        $this->forge->createTable('products', true);

        // ---------- product_colors ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'product_id' => $this->fk(),
            'name'       => ['type' => 'VARCHAR', 'constraint' => 60],
            'hex'        => ['type' => 'VARCHAR', 'constraint' => 7],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addForeignKey('product_id', 'products', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('product_colors', true);

        // ---------- cart_items ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'user_id'    => $this->fk(),
            'product_id' => $this->fk(),
            'quantity'   => ['type' => 'INT', 'constraint' => 5, 'unsigned' => true, 'default' => 1],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey(['user_id', 'product_id']);
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->addForeignKey('product_id', 'products', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('cart_items', true);

        // ---------- wishlist ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'user_id'    => $this->fk(),
            'product_id' => $this->fk(),
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey(['user_id', 'product_id']);
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->addForeignKey('product_id', 'products', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('wishlist', true);

        // ---------- orders ----------
        $this->forge->addField([
            'id'         => $this->pk(),
            'order_no'   => ['type' => 'VARCHAR', 'constraint' => 30],
            'user_id'    => $this->fk(),
            'status'     => ['type' => 'VARCHAR', 'constraint' => 20, 'default' => 'Processing'], // Processing | Shipped | Delivered
            'subtotal'   => ['type' => 'DECIMAL', 'constraint' => '12,2', 'default' => 0],
            'discount'   => ['type' => 'DECIMAL', 'constraint' => '12,2', 'default' => 0],
            'total'      => ['type' => 'DECIMAL', 'constraint' => '12,2', 'default' => 0],
            'created_at' => ['type' => 'DATETIME', 'null' => true],
            'updated_at' => ['type' => 'DATETIME', 'null' => true],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey('order_no');
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('orders', true);

        // ---------- order_items (a snapshot, so old orders keep their price) ----------
        $this->forge->addField([
            'id'               => $this->pk(),
            'order_id'         => $this->fk(),
            'product_id'       => $this->fk(),
            'name'             => ['type' => 'VARCHAR', 'constraint' => 150],
            'image_url'        => ['type' => 'TEXT'],
            'price'            => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'discount_percent' => ['type' => 'TINYINT', 'constraint' => 3, 'unsigned' => true, 'default' => 0],
            'discounted_price' => ['type' => 'DECIMAL', 'constraint' => '12,2'],
            'quantity'         => ['type' => 'INT', 'constraint' => 5, 'unsigned' => true, 'default' => 1],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addForeignKey('order_id', 'orders', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('order_items', true);
    }

    public function down()
    {
        $this->db->disableForeignKeyChecks();
        foreach (['order_items', 'orders', 'wishlist', 'cart_items', 'product_colors', 'products', 'categories', 'api_tokens', 'users'] as $t) {
            $this->forge->dropTable($t, true);
        }
        $this->db->enableForeignKeyChecks();
    }
}

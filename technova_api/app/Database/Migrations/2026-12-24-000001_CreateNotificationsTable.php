<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class CreateNotificationsTable extends Migration
{
    public function up()
    {
        // ---------- notifications ----------
        $this->forge->addField([
            'id' => [
                'type'           => 'INT',
                'constraint'     => 10,
                'unsigned'       => true,
                'auto_increment' => true,
            ],
            'user_id' => [
                'type'       => 'INT',
                'constraint' => 10,
                'unsigned'   => true,
                'null'       => true, // NULL = broadcast offer/announcement for all users
            ],
            'category' => [
                'type'       => 'VARCHAR',
                'constraint' => 20, // orders | offers | account
            ],
            'type' => [
                'type'       => 'VARCHAR',
                'constraint' => 40,
            ],
            'title' => [
                'type'       => 'VARCHAR',
                'constraint' => 150,
            ],
            'body' => [
                'type' => 'TEXT',
            ],
            'action_route' => [
                'type'       => 'VARCHAR',
                'constraint' => 60,
                'null'       => true,
            ],
            'meta_json' => [
                'type' => 'TEXT',
                'null' => true,
            ],
            'is_read' => [
                'type'       => 'TINYINT',
                'constraint' => 1,
                'default'    => 0,
            ],
            'created_at' => [
                'type' => 'DATETIME',
                'null' => true,
            ],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addKey(['user_id', 'category']);
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('notifications', true);

        // ---------- notification_reads (per-user read/dismiss state for broadcast notifications) ----------
        $this->forge->addField([
            'id' => [
                'type'           => 'INT',
                'constraint'     => 10,
                'unsigned'       => true,
                'auto_increment' => true,
            ],
            'notification_id' => [
                'type'       => 'INT',
                'constraint' => 10,
                'unsigned'   => true,
            ],
            'user_id' => [
                'type'       => 'INT',
                'constraint' => 10,
                'unsigned'   => true,
            ],
            'is_dismissed' => [
                'type'       => 'TINYINT',
                'constraint' => 1,
                'default'    => 0,
            ],
            'read_at' => [
                'type' => 'DATETIME',
                'null' => true,
            ],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addUniqueKey(['notification_id', 'user_id']);
        $this->forge->addForeignKey('notification_id', 'notifications', 'id', 'CASCADE', 'CASCADE');
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('notification_reads', true);

        // Seed initial Offers & Promotions and Product broadcast notifications
        $now = date('Y-m-d H:i:s');
        $this->db->table('notifications')->insertBatch([
            [
                'user_id'      => null,
                'category'     => 'offers',
                'type'         => 'special_discount',
                'title'        => 'Special discounts available.',
                'body'         => 'Enjoy up to 20% off on selected electronics and accessories.',
                'action_route' => '/home',
                'meta_json'    => json_encode(['badge' => '20% OFF']),
                'is_read'      => 0,
                'created_at'   => $now,
            ],
            [
                'user_id'      => null,
                'category'     => 'offers',
                'type'         => 'festival_sale',
                'title'        => 'Festival sales are live.',
                'body'         => 'Celebrate with exclusive festival bundles, instant savings, and priority delivery.',
                'action_route' => '/home',
                'meta_json'    => json_encode(['badge' => 'FESTIVAL']),
                'is_read'      => 0,
                'created_at'   => $now,
            ],
            [
                'user_id'      => null,
                'category'     => 'offers',
                'type'         => 'coupon_code',
                'title'        => 'New coupon code: TECH20.',
                'body'         => 'Apply code TECH20 at checkout to unlock extra savings on your next order.',
                'action_route' => '/cart',
                'meta_json'    => json_encode(['code' => 'TECH20']),
                'is_read'      => 0,
                'created_at'   => $now,
            ],
            [
                'user_id'      => null,
                'category'     => 'offers',
                'type'         => 'limited_time_offer',
                'title'        => 'Limited-time offer.',
                'body'         => 'Flash deals on flagship headphones and smartwatches—ending tonight!',
                'action_route' => '/home',
                'meta_json'    => json_encode(['badge' => 'FLASH']),
                'is_read'      => 0,
                'created_at'   => $now,
            ],
            [
                'user_id'      => null,
                'category'     => 'products',
                'type'         => 'new_product',
                'title'        => 'New product available.',
                'body'         => 'Discover the latest flagship smartphones, laptops, and smartwatches now in TechNova.',
                'action_route' => '/home',
                'meta_json'    => json_encode(['badge' => 'NEW']),
                'is_read'      => 0,
                'created_at'   => $now,
            ],
            [
                'user_id'      => null,
                'category'     => 'products',
                'type'         => 'back_in_stock',
                'title'        => 'Product back in stock.',
                'body'         => 'Popular TechNova gadgets are restocked and ready to ship.',
                'action_route' => '/home',
                'meta_json'    => json_encode(['badge' => 'RESTOCK']),
                'is_read'      => 0,
                'created_at'   => $now,
            ],
        ]);
    }

    public function down()
    {
        $this->db->disableForeignKeyChecks();
        $this->forge->dropTable('notification_reads', true);
        $this->forge->dropTable('notifications', true);
        $this->db->enableForeignKeyChecks();
    }
}

<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class AddRazorpayToOrders extends Migration
{
    public function up()
    {
        $this->forge->addColumn('orders', [
            'razorpay_order_id'   => ['type' => 'VARCHAR', 'constraint' => 40, 'null' => true, 'unique' => true],
            'razorpay_payment_id' => ['type' => 'VARCHAR', 'constraint' => 40, 'null' => true],
        ]);
    }

    public function down()
    {
        $this->forge->dropColumn('orders', ['razorpay_order_id', 'razorpay_payment_id']);
    }
}

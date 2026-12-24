<?php

namespace App\Commands;

use App\Libraries\OrderReceipt;
use CodeIgniter\CLI\BaseCommand;
use CodeIgniter\CLI\CLI;

class SendReceipt extends BaseCommand
{
    protected $group       = 'App';
    protected $name        = 'receipt:send';
    protected $description = 'Generates and emails the PDF receipt for an order.';
    protected $usage       = 'receipt:send <order_id> <payment_id> [razorpay_order_id]';

    public function run(array $params)
    {
        $orderId         = (int) ($params[0] ?? 0);
        $paymentId       = (string) ($params[1] ?? '');
        $razorpayOrderId = (string) ($params[2] ?? '');

        if ($orderId <= 0 || $paymentId === '') {
            CLI::error('Usage: php spark receipt:send <order_id> <payment_id> [razorpay_order_id]');
            return;
        }

        OrderReceipt::sendByOrderId($orderId, $paymentId, $razorpayOrderId);
    }
}

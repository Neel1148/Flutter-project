<?php

namespace App\Libraries;

use Dompdf\Dompdf;
use Dompdf\Options;

class OrderReceipt
{
    private const GST_RATE = 0.18;

    /** Dispatches receipt generation & email in a detached background process so checkout responds immediately. */
    public static function sendAsync(int $orderId, string $paymentId, string $razorpayOrderId = ''): void
    {
        $spark = ROOTPATH . 'spark';
        $php   = PHP_BINARY !== '' ? PHP_BINARY : 'php';

        try {
            if (DIRECTORY_SEPARATOR === '\\' && function_exists('popen')) {
                $cmd = 'start /B "" '
                    . escapeshellarg($php) . ' '
                    . escapeshellarg($spark) . ' receipt:send '
                    . $orderId . ' '
                    . escapeshellarg($paymentId)
                    . ($razorpayOrderId !== '' ? ' ' . escapeshellarg($razorpayOrderId) : '')
                    . ' > NUL 2>&1';
                $handle = @popen($cmd, 'r');
                if (is_resource($handle)) {
                    pclose($handle);
                    return;
                }
            } elseif (function_exists('exec')) {
                $cmd = escapeshellarg($php) . ' '
                    . escapeshellarg($spark) . ' receipt:send '
                    . $orderId . ' '
                    . escapeshellarg($paymentId)
                    . ($razorpayOrderId !== '' ? ' ' . escapeshellarg($razorpayOrderId) : '')
                    . ' > /dev/null 2>&1 &';
                @exec($cmd);
                return;
            }
        } catch (\Throwable $e) {
            log_message('error', 'Async receipt dispatch failed, falling back to sync: ' . $e->getMessage());
        }

        self::sendByOrderId($orderId, $paymentId, $razorpayOrderId);
    }

    /** Loads the order + user from the database and sends the PDF receipt email. */
    public static function sendByOrderId(int $orderId, string $paymentId, string $razorpayOrderId = ''): void
    {
        $db    = db_connect();
        $order = $db->table('orders')->where('id', $orderId)->get()->getRowArray();
        if (! $order) {
            log_message('error', "Receipt not sent: order {$orderId} not found.");
            return;
        }

        $user = $db->table('users')->where('id', (int) $order['user_id'])->get()->getRowArray();
        if (! $user) {
            log_message('error', "Receipt not sent: user {$order['user_id']} not found.");
            return;
        }

        $itemRows = $db->table('order_items')->where('order_id', $orderId)->orderBy('id')->get()->getResultArray();
        $items    = array_map(static fn ($i) => [
            'quantity' => (int) $i['quantity'],
            'product'  => [
                'id'               => (int) $i['product_id'],
                'name'             => $i['name'],
                'image_url'        => $i['image_url'],
                'price'            => (float) $i['price'],
                'discount_percent' => (int) $i['discount_percent'],
                'discounted_price' => (float) $i['discounted_price'],
            ],
        ], $itemRows);

        $formattedOrder = [
            'id'       => $order['order_no'],
            'date'     => date('c', strtotime($order['created_at'])),
            'status'   => $order['status'],
            'subtotal' => (float) $order['subtotal'],
            'discount' => (float) $order['discount'],
            'total'    => (float) $order['total'],
            'items'    => $items,
        ];

        self::send($user, $formattedOrder, $paymentId, $razorpayOrderId);
    }

    /** Generates a PDF tax invoice/receipt and emails it. A mail problem is logged and never fails the order. */
    public static function send(array $user, array $order, string $paymentId, string $razorpayOrderId = ''): void
    {
        try {
            $config = config('Email');
            if (empty($user['email']) || $config->SMTPUser === '' || $config->SMTPPass === '') {
                log_message('error', 'Receipt not sent: email or SMTP settings are missing.');

                return;
            }
            $config->SMTPTimeout = 10; // keep checkout quick if the mail server is slow

            $pdfBytes = self::buildPdf($user, $order, $paymentId, $razorpayOrderId);
            $filename = 'TechNova_Receipt_' . preg_replace('/[^A-Za-z0-9_-]/', '', (string) $order['id']) . '.pdf';

            $total   = (float) ($order['total'] ?? 0);
            $taxable = round($total / (1 + self::GST_RATE), 2);
            $gst     = round($total - $taxable, 2);
            $address = trim((string) ($user['address'] ?? ''));
            $money   = static fn ($n) => '&#8377;' . number_format((float) $n, 2);

            $emailBody = '<div style="font-family:Arial,sans-serif;max-width:560px;margin:0 auto;padding:24px;border:1px solid #e5e7eb;border-radius:12px;">'
                . '<h2 style="color:#101828;margin-top:0;">Thank you for your order, ' . esc($user['name'] ?? 'there') . '!</h2>'
                . '<p style="color:#475467;">Your order <b>' . esc($order['id']) . '</b> is confirmed. '
                . 'Your detailed PDF tax invoice / receipt (including 18% GST breakdown) is attached to this email.</p>'
                . '<p style="color:#475467;line-height:1.6;">'
                . '<b>Date:</b> ' . date('d M Y, h:i A', strtotime($order['date'])) . '<br>'
                . '<b>Status:</b> ' . esc($order['status'] ?? 'Processing') . '<br>'
                . '<b>Delivery Address:</b> ' . ($address !== '' ? esc($address) : 'Not provided') . '<br>'
                . '<b>Payment ID:</b> ' . esc($paymentId) . '<br>'
                . ($razorpayOrderId !== '' ? '<b>Razorpay Order ID:</b> ' . esc($razorpayOrderId) . '<br>' : '')
                . '<b>Subtotal (MRP):</b> ' . $money($order['subtotal'] ?? 0) . '<br>'
                . '<b>Discount:</b> -' . $money($order['discount'] ?? 0) . '<br>'
                . '<b>Taxable Amount:</b> ' . $money($taxable) . '<br>'
                . '<b>GST (18% Incl.):</b> ' . $money($gst) . '<br>'
                . '<b>Total Paid:</b> ' . $money($total)
                . '</p>'
                . '</div>';

            $mail = \Config\Services::email($config, false);
            $mail->setFrom($config->fromEmail ?: $config->SMTPUser, $config->fromName);
            $mail->setTo($user['email']);
            $mail->setSubject('Your TechNova receipt & invoice - ' . $order['id']);
            $mail->setMailType('html');
            $mail->setMessage($emailBody);
            $mail->attach($pdfBytes, 'attachment', $filename, 'application/pdf');

            if (! $mail->send(false)) {
                log_message('error', 'Receipt not sent for order ' . $order['id'] . ': ' . $mail->printDebugger(['headers', 'subject']));
            }
        } catch (\Throwable $e) {
            log_message('error', 'Receipt error: ' . $e->getMessage());
        }
    }

    /** Renders the full order receipt + GST invoice as raw PDF bytes. */
    public static function buildPdf(array $user, array $order, string $paymentId, string $razorpayOrderId = ''): string
    {
        $money = static fn ($n) => '&#8377;' . number_format((float) $n, 2);

        $total    = (float) ($order['total'] ?? 0);
        $subtotal = (float) ($order['subtotal'] ?? 0);
        $discount = (float) ($order['discount'] ?? 0);
        $taxable  = round($total / (1 + self::GST_RATE), 2);
        $totalGst = round($total - $taxable, 2);
        $cgst     = round($totalGst / 2, 2);
        $sgst     = round($totalGst - $cgst, 2);

        $rows     = '';
        $totalQty = 0;
        foreach ($order['items'] as $idx => $item) {
            $p          = $item['product'];
            $qty        = (int) $item['quantity'];
            $totalQty  += $qty;
            $mrp        = (float) ($p['price'] ?? $p['discounted_price']);
            $discPct    = (int) ($p['discount_percent'] ?? 0);
            $unit       = (float) $p['discounted_price'];
            $lineTotal  = $unit * $qty;
            $lineTax    = round($lineTotal / (1 + self::GST_RATE), 2);
            $lineGst    = round($lineTotal - $lineTax, 2);

            $rows .= '<tr>'
                . '<td style="padding:8px;border-bottom:1px solid #e5e7eb;">' . ($idx + 1) . '</td>'
                . '<td style="padding:8px;border-bottom:1px solid #e5e7eb;">' . esc($p['name']) . '</td>'
                . '<td align="center" style="padding:8px;border-bottom:1px solid #e5e7eb;">' . $qty . '</td>'
                . '<td align="right" style="padding:8px;border-bottom:1px solid #e5e7eb;">' . $money($mrp) . '</td>'
                . '<td align="center" style="padding:8px;border-bottom:1px solid #e5e7eb;">' . ($discPct > 0 ? $discPct . '%' : '-') . '</td>'
                . '<td align="right" style="padding:8px;border-bottom:1px solid #e5e7eb;">' . $money($unit) . '</td>'
                . '<td align="right" style="padding:8px;border-bottom:1px solid #e5e7eb;">' . $money($lineTax) . '</td>'
                . '<td align="right" style="padding:8px;border-bottom:1px solid #e5e7eb;">' . $money($lineGst) . '</td>'
                . '<td align="right" style="padding:8px;border-bottom:1px solid #e5e7eb;font-weight:bold;">' . $money($lineTotal) . '</td>'
                . '</tr>';
        }

        $phone   = trim((string) ($user['phone'] ?? ''));
        $address = trim((string) ($user['address'] ?? ''));
        $orderId = (string) ($order['id'] ?? '');
        $status  = (string) ($order['status'] ?? 'Processing');
        $emailCfg = config('Email');
        $supportEmail = $emailCfg->fromEmail ?: $emailCfg->SMTPUser;

        $html = '<!DOCTYPE html><html><head><meta charset="UTF-8"><style>'
            . 'body{font-family:"DejaVu Sans",Arial,sans-serif;color:#101828;font-size:11.5px;margin:24px;}'
            . '.header{background:#101828;color:#ffffff;padding:18px 22px;border-radius:10px;margin-bottom:16px;}'
            . '.header table{width:100%;border-collapse:collapse;}'
            . '.brand{font-size:21px;font-weight:bold;letter-spacing:0.5px;}'
            . '.sub{color:#93c5fd;font-size:11px;margin-top:3px;}'
            . 'table.meta{width:100%;margin-bottom:16px;border-collapse:collapse;background:#F8FAFC;border:1px solid #e5e7eb;}'
            . 'table.meta td{padding:10px 12px;vertical-align:top;line-height:1.55;}'
            . 'table.items{width:100%;border-collapse:collapse;margin-bottom:16px;font-size:10.5px;}'
            . 'table.items th{background:#F2F4F9;color:#101828;padding:8px;text-align:left;border-bottom:2px solid #cbd5e1;}'
            . '.summary-wrap{width:100%;border-collapse:collapse;}'
            . '.gst-box{background:#F8FAFC;border:1px solid #e5e7eb;padding:10px 12px;border-radius:8px;font-size:10.5px;line-height:1.55;}'
            . '.totals{width:100%;border-collapse:collapse;}'
            . '.totals td{padding:5px 0;}'
            . '.grand td{border-top:2px solid #101828;padding-top:8px;font-size:14px;font-weight:bold;color:#2563EB;}'
            . '.footer{margin-top:24px;font-size:10px;color:#667085;text-align:center;border-top:1px solid #e5e7eb;padding-top:10px;}'
            . '</style></head><body>'
            . '<div class="header"><table><tr>'
            . '<td><div class="brand">TechNova</div><div class="sub">Tax Invoice &amp; Order Receipt</div></td>'
            . '<td align="right" style="font-size:10.5px;line-height:1.5;">'
            . '<b>Invoice No:</b> INV-' . esc($orderId) . '<br>'
            . '<b>GSTIN:</b> 24AABCT1234F1Z5<br>'
            . ($supportEmail !== '' ? '<b>Support:</b> ' . esc($supportEmail) : '')
            . '</td>'
            . '</tr></table></div>'
            . '<table class="meta"><tr>'
            . '<td width="52%">'
            . '<b style="color:#2563EB;">BILLED &amp; SHIPPED TO</b><br>'
            . '<b>' . esc($user['name'] ?? 'Customer') . '</b><br>'
            . 'Email: ' . esc($user['email'] ?? '') . '<br>'
            . ($phone !== '' ? 'Phone: +91 ' . esc($phone) . '<br>' : '')
            . ($address !== '' ? 'Address: ' . esc($address) : 'Address: Not provided')
            . '</td>'
            . '<td width="48%" align="right">'
            . '<b style="color:#2563EB;">ORDER &amp; PAYMENT DETAILS</b><br>'
            . '<b>Order ID:</b> ' . esc($orderId) . '<br>'
            . '<b>Order Date:</b> ' . date('d M Y, h:i A', strtotime($order['date'])) . '<br>'
            . '<b>Order Status:</b> ' . esc($status) . '<br>'
            . '<b>Payment Method:</b> Razorpay<br>'
            . '<b>Payment ID:</b> ' . esc($paymentId) . '<br>'
            . ($razorpayOrderId !== '' ? '<b>Razorpay Order:</b> ' . esc($razorpayOrderId) : '')
            . '</td>'
            . '</tr></table>'
            . '<table class="items">'
            . '<tr>'
            . '<th>#</th>'
            . '<th>Item</th>'
            . '<th style="text-align:center;">Qty</th>'
            . '<th style="text-align:right;">MRP</th>'
            . '<th style="text-align:center;">Disc</th>'
            . '<th style="text-align:right;">Rate</th>'
            . '<th style="text-align:right;">Taxable</th>'
            . '<th style="text-align:right;">GST 18%</th>'
            . '<th style="text-align:right;">Total</th>'
            . '</tr>'
            . $rows
            . '</table>'
            . '<table class="summary-wrap"><tr>'
            . '<td width="50%" valign="top" style="padding-right:16px;">'
            . '<div class="gst-box">'
            . '<b>GST Summary (18% Inclusive)</b><br>'
            . 'Total Items: ' . $totalQty . '<br>'
            . 'Taxable Value: ' . $money($taxable) . '<br>'
            . 'CGST (9%): ' . $money($cgst) . '<br>'
            . 'SGST (9%): ' . $money($sgst) . '<br>'
            . '<b>Total Tax (18% GST): ' . $money($totalGst) . '</b>'
            . '</div>'
            . '</td>'
            . '<td width="50%" valign="top">'
            . '<table class="totals">'
            . '<tr><td>Subtotal (MRP)</td><td align="right">' . $money($subtotal) . '</td></tr>'
            . '<tr><td>Discount</td><td align="right" style="color:#16a34a;">-' . $money($discount) . '</td></tr>'
            . '<tr><td>Delivery Charges</td><td align="right" style="color:#16a34a;">FREE</td></tr>'
            . '<tr><td>Taxable Value (Excl. GST)</td><td align="right">' . $money($taxable) . '</td></tr>'
            . '<tr><td>CGST (9%)</td><td align="right">' . $money($cgst) . '</td></tr>'
            . '<tr><td>SGST (9%)</td><td align="right">' . $money($sgst) . '</td></tr>'
            . '<tr class="grand"><td>Total Paid</td><td align="right">' . $money($total) . '</td></tr>'
            . '</table>'
            . '</td>'
            . '</tr></table>'
            . '<div class="footer">This is a computer-generated tax invoice &amp; receipt and does not require a physical signature. Thank you for shopping with TechNova!</div>'
            . '</body></html>';

        $options = new Options();
        $options->set('defaultFont', 'DejaVu Sans');
        $dompdf = new Dompdf($options);
        $dompdf->loadHtml($html, 'UTF-8');
        $dompdf->setPaper('A4', 'portrait');
        $dompdf->render();

        return $dompdf->output();
    }
}

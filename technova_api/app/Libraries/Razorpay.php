<?php

namespace App\Libraries;

class Razorpay
{
    public static function keyId(): string
    {
        return trim((string) env('RAZORPAY_KEY_ID', ''));
    }

    public static function keySecret(): string
    {
        return trim((string) env('RAZORPAY_KEY_SECRET', ''));
    }

    public static function isConfigured(): bool
    {
        return self::keyId() !== '' && self::keySecret() !== '';
    }

    /** Creates a Razorpay order, or returns null if Razorpay refuses. */
    public static function createOrder(int $paise, int $userId): ?array
    {
        if (! self::isConfigured()) {
            return null;
        }

        try {
            $res = service('curlrequest')->post('https://api.razorpay.com/v1/orders', [
                'auth'        => [self::keyId(), self::keySecret()],
                'json'        => ['amount' => $paise, 'currency' => 'INR', 'notes' => ['user_id' => (string) $userId]],
                'http_errors' => false,
                'timeout'     => 10,
            ]);
        } catch (\Throwable $e) {
            log_message('error', 'Razorpay createOrder failed: ' . $e->getMessage());
            return null;
        }

        if ($res->getStatusCode() !== 200) {
            log_message('error', 'Razorpay createOrder HTTP ' . $res->getStatusCode() . ': ' . $res->getBody());
            return null;
        }

        return json_decode((string) $res->getBody(), true);
    }

    public static function fetchOrder(string $orderId): ?array
    {
        if (! self::isConfigured()) {
            return null;
        }

        try {
            $res = service('curlrequest')->get('https://api.razorpay.com/v1/orders/' . rawurlencode($orderId), [
                'auth'        => [self::keyId(), self::keySecret()],
                'http_errors' => false,
                'timeout'     => 10,
            ]);
        } catch (\Throwable $e) {
            log_message('error', 'Razorpay fetchOrder failed: ' . $e->getMessage());
            return null;
        }

        if ($res->getStatusCode() !== 200) {
            log_message('error', 'Razorpay fetchOrder HTTP ' . $res->getStatusCode() . ': ' . $res->getBody());
            return null;
        }

        return json_decode((string) $res->getBody(), true);
    }

    public static function validSignature(string $orderId, string $paymentId, string $signature): bool
    {
        $secret = self::keySecret();
        if ($secret === '' || $orderId === '' || $paymentId === '' || $signature === '') {
            return false;
        }

        $expected = hash_hmac('sha256', $orderId . '|' . $paymentId, $secret);

        return hash_equals($expected, $signature);
    }
}

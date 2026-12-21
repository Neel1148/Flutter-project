<?php

namespace App\Libraries;

/**
 * Holds the logged-in user for the current request (set by the ApiAuth filter).
 */
class CurrentUser
{
    private static ?array $user = null;

    public static function set(?array $user): void
    {
        self::$user = $user;
    }

    public static function get(): ?array
    {
        return self::$user;
    }

    public static function id(): int
    {
        return (int) (self::$user['id'] ?? 0);
    }
}

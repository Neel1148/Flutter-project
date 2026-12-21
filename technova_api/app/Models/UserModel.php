<?php

namespace App\Models;

use CodeIgniter\Model;

class UserModel extends Model
{
    protected $table            = 'users';
    protected $primaryKey       = 'id';
    protected $returnType       = 'array';
    protected $allowedFields    = ['name', 'email', 'phone', 'password', 'address', 'photo'];
    protected $useTimestamps    = true;

    /** Public (safe) version of a user row. */
    public static function publicData(array $u): array
    {
        return [
            'id'      => (int) $u['id'],
            'name'    => $u['name'],
            'email'   => $u['email'],
            'phone'   => $u['phone'] ?? '',
            'address' => $u['address'] ?? '',
            'photo'   => $u['photo'] ?? '',
        ];
    }

    /** Creates a token for the user and returns the PLAIN token (only its hash is stored). */
    public function issueToken(int $userId): string
    {
        $plain = bin2hex(random_bytes(32));
        $this->db->table('api_tokens')->insert([
            'user_id'    => $userId,
            'token_hash' => hash('sha256', $plain),
            'created_at' => date('Y-m-d H:i:s'),
        ]);

        return $plain;
    }
}

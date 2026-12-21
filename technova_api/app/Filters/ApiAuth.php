<?php

namespace App\Filters;

use App\Libraries\CurrentUser;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Checks the "Authorization: Bearer <token>" header against the api_tokens table.
 */
class ApiAuth implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        $header = $request->getHeaderLine('Authorization');

        if (! preg_match('/^Bearer\s+(.+)$/i', $header, $m)) {
            return $this->deny();
        }

        $user = db_connect()->table('api_tokens')
            ->select('users.*')
            ->join('users', 'users.id = api_tokens.user_id')
            ->where('api_tokens.token_hash', hash('sha256', trim($m[1])))
            ->get()
            ->getRowArray();

        if (! $user) {
            return $this->deny();
        }

        unset($user['password']);
        CurrentUser::set($user);
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
    }

    private function deny(): ResponseInterface
    {
        return service('response')
            ->setStatusCode(401)
            ->setJSON(['status' => false, 'message' => 'Unauthorized. Please login again.', 'data' => null]);
    }
}

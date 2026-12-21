<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Libraries\CurrentUser;
use CodeIgniter\API\ResponseTrait;

/**
 * Shared helpers for every API controller.
 * Every response looks like: { "status": bool, "message": string, "data": ..., "errors": ... }
 */
abstract class BaseApi extends BaseController
{
    use ResponseTrait;

    protected $format = 'json';

    /** Reads a JSON body (falls back to form-data). */
    protected function input(): array
    {
        $json = json_decode((string) $this->request->getBody(), true);

        if (is_array($json)) {
            return $json;
        }

        return $this->request->getPost() ?? [];
    }

    protected function success($data = null, string $message = 'OK', int $code = 200)
    {
        return $this->respond(['status' => true, 'message' => $message, 'data' => $data], $code);
    }

    protected function error(string $message, int $code = 400, $errors = null)
    {
        return $this->respond(['status' => false, 'message' => $message, 'data' => null, 'errors' => $errors], $code);
    }

    protected function userId(): int
    {
        return CurrentUser::id();
    }

    protected function user(): array
    {
        return CurrentUser::get() ?? [];
    }
}

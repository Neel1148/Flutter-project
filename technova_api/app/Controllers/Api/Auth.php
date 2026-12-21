<?php

namespace App\Controllers\Api;

use App\Models\UserModel;

class Auth extends BaseApi
{
    /** POST /api/auth/register  { name, email, phone, password } */
    public function register()
    {
        $data          = $this->input();
        $data['email'] = strtolower(trim((string) ($data['email'] ?? '')));

        $rules = [
            'name'     => 'required|min_length[3]|max_length[100]',
            'email'    => 'required|valid_email|max_length[150]|is_unique[users.email]',
            'phone'    => ['permit_empty', 'regex_match[/^[6-9][0-9]{9}$/]'],
            'password' => 'required|min_length[6]|max_length[100]',
        ];
        $messages = [
            'email' => ['is_unique' => 'This email is already registered.'],
            'phone' => ['regex_match' => 'Enter a valid 10-digit mobile number.'],
        ];

        if (! $this->validateData($data, $rules, $messages)) {
            return $this->error('Validation failed', 422, $this->validator->getErrors());
        }

        $users = new UserModel();
        $id    = $users->insert([
            'name'     => trim($data['name']),
            'email'    => $data['email'],
            'phone'    => $data['phone'] ?? null,
            'password' => password_hash($data['password'], PASSWORD_DEFAULT),
        ]);

        return $this->success([
            'token' => $users->issueToken((int) $id),
            'user'  => UserModel::publicData($users->find($id)),
        ], 'Account created', 201);
    }

    /** POST /api/auth/login  { email, password } */
    public function login()
    {
        $data     = $this->input();
        $email    = strtolower(trim((string) ($data['email'] ?? '')));
        $password = (string) ($data['password'] ?? '');

        if ($email === '' || $password === '') {
            return $this->error('Email and password are required', 422);
        }

        $users = new UserModel();
        $user  = $users->where('email', $email)->first();

        if (! $user || empty($user['password']) || ! password_verify($password, $user['password'])) {
            return $this->error('Invalid email or password', 401);
        }

        return $this->success([
            'token' => $users->issueToken((int) $user['id']),
            'user'  => UserModel::publicData($user),
        ], 'Login successful');
    }

    /**
     * POST /api/auth/google  { id_token }
     * id_token = FirebaseAuth user.getIdToken() from the Flutter app (after Google sign-in).
     * It is verified with Firebase's own "accounts:lookup" endpoint.
     */
    public function google()
    {
        $idToken = (string) ($this->input()['id_token'] ?? '');
        if ($idToken === '') {
            return $this->error('id_token is required', 422);
        }

        $apiKey = (string) env('firebase.apiKey');
        if ($apiKey === '') {
            return $this->error('Server is missing firebase.apiKey in .env', 500);
        }

        try {
            $res = \Config\Services::curlrequest()->post(
                'https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=' . $apiKey,
                ['json' => ['idToken' => $idToken], 'http_errors' => false, 'timeout' => 10]
            );
        } catch (\Throwable $e) {
            return $this->error('Could not verify Google login: ' . $e->getMessage(), 502);
        }

        $info = json_decode((string) $res->getBody(), true)['users'][0] ?? null;
        if ($res->getStatusCode() !== 200 || ! $info || empty($info['email'])) {
            return $this->error('Invalid Google token', 401);
        }

        $email = strtolower($info['email']);
        $users = new UserModel();
        $user  = $users->where('email', $email)->first();

        if (! $user) {
            $id = $users->insert([
                'name'  => $info['displayName'] ?? explode('@', $email)[0],
                'email' => $email,
                'photo' => $info['photoUrl'] ?? null,
            ]);
            $user = $users->find($id);
        } elseif (empty($user['photo']) && ! empty($info['photoUrl'])) {
            $users->update($user['id'], ['photo' => $info['photoUrl']]);
            $user['photo'] = $info['photoUrl'];
        }

        return $this->success([
            'token' => $users->issueToken((int) $user['id']),
            'user'  => UserModel::publicData($user),
        ], 'Login successful');
    }

    /** POST /api/auth/logout  (needs token) */
    public function logout()
    {
        if (preg_match('/^Bearer\s+(.+)$/i', $this->request->getHeaderLine('Authorization'), $m)) {
            db_connect()->table('api_tokens')->where('token_hash', hash('sha256', trim($m[1])))->delete();
        }

        return $this->success(null, 'Logged out');
    }
}

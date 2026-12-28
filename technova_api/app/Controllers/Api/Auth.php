<?php

namespace App\Controllers\Api;

use App\Libraries\Notifier;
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

        Notifier::welcome((int) $id, trim($data['name']));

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

        Notifier::loginAlert((int) $user['id'], 'email');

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

        $email     = strtolower($info['email']);
        $users     = new UserModel();
        $user      = $users->where('email', $email)->first();
        $isNewUser = false;

        if (! $user) {
            $id = $users->insert([
                'name'  => $info['displayName'] ?? explode('@', $email)[0],
                'email' => $email,
                'photo' => $info['photoUrl'] ?? null,
            ]);
            $user      = $users->find($id);
            $isNewUser = true;
        } elseif (empty($user['photo']) && ! empty($info['photoUrl'])) {
            $users->update($user['id'], ['photo' => $info['photoUrl']]);
            $user['photo'] = $info['photoUrl'];
        }

        if ($isNewUser) {
            Notifier::welcome((int) $user['id'], (string) ($user['name'] ?? ''));
        } else {
            Notifier::loginAlert((int) $user['id'], 'google');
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

    /** POST /api/auth/forgot-password  { email } */
    public function forgotPassword()
    {
        $data          = $this->input();
        $data['email'] = strtolower(trim((string) ($data['email'] ?? '')));

        if (! $this->validateData($data, ['email' => 'required|valid_email|max_length[150]'])) {
            return $this->error('Enter a valid email.', 422, $this->validator->getErrors());
        }

        $email = $data['email'];
        $user  = (new UserModel())->where('email', $email)->first();

        if ($user) {
            $emailCfg  = config('Email');
            $smtpUser  = trim($emailCfg->SMTPUser);
            $smtpPass  = trim($emailCfg->SMTPPass);
            $fromEmail = trim($emailCfg->fromEmail) !== '' ? trim($emailCfg->fromEmail) : $smtpUser;

            if ($emailCfg->SMTPHost === '' || $smtpUser === '' || $smtpPass === '' || $fromEmail === '') {
                return $this->error(
                    'SMTP is not configured. Set email.fromEmail, email.SMTPUser, and email.SMTPPass in technova_api/.env.',
                    500
                );
            }

            $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
            $db   = db_connect();
            $db->table('password_resets')->where('email', $email)->delete();
            $db->table('password_resets')->insert([
                'email'      => $email,
                'code_hash'  => password_hash($code, PASSWORD_DEFAULT),
                'expires_at' => date('Y-m-d H:i:s', time() + 900),
                'created_at' => date('Y-m-d H:i:s'),
            ]);

            try {
                $mailer = \Config\Services::email($emailCfg, false);
                $mailer->setFrom($fromEmail, $emailCfg->fromName ?: 'TechNova');
                $mailer->setTo($email);
                $mailer->setSubject('TechNova Password Reset Code');
                $mailer->setMessage(
                    '<div style="font-family:Arial,sans-serif;max-width:480px;margin:0 auto;padding:24px;border:1px solid #e5e7eb;border-radius:12px;">'
                    . '<h2 style="color:#101828;margin-top:0;">TechNova Password Reset</h2>'
                    . '<p style="color:#475467;">Use the verification code below to reset your password:</p>'
                    . '<div style="font-size:32px;font-weight:700;letter-spacing:6px;color:#2563EB;background:#F2F4F9;padding:16px;text-align:center;border-radius:8px;margin:20px 0;">'
                    . $code
                    . '</div>'
                    . '<p style="color:#667085;font-size:13px;">This code expires in 15 minutes. If you did not request this, you can safely ignore this email.</p>'
                    . '</div>'
                );
                $mailer->setAltMessage("Your TechNova password reset code is: {$code}\n\nThis code expires in 15 minutes.");

                if (! $mailer->send(false)) {
                    log_message('error', 'Password reset email failed: ' . $mailer->printDebugger(['headers', 'subject']));
                    return $this->error('Could not send reset email. Check your SMTP settings in technova_api/.env.', 502);
                }
            } catch (\Throwable $e) {
                log_message('error', 'Password reset email exception: ' . $e->getMessage());
                return $this->error('Could not send reset email: ' . $e->getMessage(), 502);
            }
        }

        return $this->success(null, 'If that account exists, a code was emailed to it.');
    }

    /** POST /api/auth/reset-password  { email, code, password } */
    public function resetPassword()
    {
        $data          = $this->input();
        $data['email'] = strtolower(trim((string) ($data['email'] ?? '')));
        $data['code']  = trim((string) ($data['code'] ?? ''));

        $rules = [
            'email'    => 'required|valid_email|max_length[150]',
            'code'     => 'required|exact_length[6]',
            'password' => 'required|min_length[8]|max_length[100]',
        ];

        if (! $this->validateData($data, $rules)) {
            return $this->error('Invalid reset details.', 422, $this->validator->getErrors());
        }

        $db  = db_connect();
        $row = $db->table('password_resets')
            ->where('email', $data['email'])
            ->orderBy('id', 'DESC')
            ->get()
            ->getRowArray();

        if (! $row || strtotime((string) $row['expires_at']) < time() || ! password_verify($data['code'], (string) $row['code_hash'])) {
            return $this->error('Invalid or expired reset code.', 422);
        }

        $users = new UserModel();
        $user  = $users->where('email', $data['email'])->first();
        if (! $user) {
            return $this->error('Invalid or expired reset code.', 422);
        }

        $users->update($user['id'], [
            'password' => password_hash($data['password'], PASSWORD_DEFAULT),
        ]);
        $db->table('password_resets')->where('email', $data['email'])->delete();
        $db->table('api_tokens')->where('user_id', $user['id'])->delete();
        Notifier::passwordChanged((int) $user['id']);

        return $this->success(null, 'Password updated');
    }
}

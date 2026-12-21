<?php

namespace App\Controllers\Api;

use App\Models\UserModel;

class Profile extends BaseApi
{
    /** GET /api/profile */
    public function show()
    {
        $db = db_connect();
        $id = $this->userId();

        return $this->success(UserModel::publicData($this->user()) + [
            'orders_count'   => $db->table('orders')->where('user_id', $id)->countAllResults(),
            'wishlist_count' => $db->table('wishlist')->where('user_id', $id)->countAllResults(),
            'cart_count'     => (int) ($db->table('cart_items')->selectSum('quantity', 'q')
                ->where('user_id', $id)->get()->getRow()->q ?? 0),
        ]);
    }

    /** PUT /api/profile  { name, email, phone, address } */
    public function update()
    {
        $data          = $this->input();
        $data['email'] = strtolower(trim((string) ($data['email'] ?? $this->user()['email'])));
        $users         = new UserModel();

        $rules = [
            'name'  => 'required|min_length[3]|max_length[100]',
            'email' => 'required|valid_email|max_length[150]',
            'phone' => ['permit_empty', 'regex_match[/^[6-9][0-9]{9}$/]'],
        ];
        if (! $this->validateData($data, $rules)) {
            return $this->error('Validation failed', 422, $this->validator->getErrors());
        }

        $taken = $users->where('email', $data['email'])->where('id !=', $this->userId())->first();
        if ($taken) {
            return $this->error('This email is already used by another account.', 422);
        }

        $update = [
            'name'  => trim($data['name']),
            'email' => $data['email'],
            'phone' => $data['phone'] ?? null,
        ];
        if (array_key_exists('address', $data)) {
            $update['address'] = $data['address'];
        }
        $users->update($this->userId(), $update);

        return $this->success(UserModel::publicData($users->find($this->userId())), 'Profile updated');
    }
}

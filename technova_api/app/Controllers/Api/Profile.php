<?php

namespace App\Controllers\Api;

use App\Libraries\Notifier;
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
        Notifier::profileUpdated($this->userId());

        return $this->success(UserModel::publicData($users->find($this->userId())), 'Profile updated');
    }

    /** POST /api/profile/photo  (multipart field: photo) */
    public function uploadPhoto()
    {
        $file = $this->request->getFile('photo');
        if (! $file || ! $file->isValid()) {
            return $this->error('Please select a valid image file.', 422);
        }

        $rules = [
            'photo' => 'uploaded[photo]|is_image[photo]|max_size[photo,5120]|ext_in[photo,jpg,jpeg,png,webp]',
        ];
        if (! $this->validate($rules)) {
            return $this->error('Only JPG, PNG, or WEBP images up to 5 MB are allowed.', 422, $this->validator->getErrors());
        }

        $dir = FCPATH . 'uploads' . DIRECTORY_SEPARATOR . 'avatars';
        if (! is_dir($dir) && ! mkdir($dir, 0775, true) && ! is_dir($dir)) {
            return $this->error('Could not prepare upload directory.', 500);
        }

        $ext     = strtolower($file->guessExtension() ?: $file->getExtension() ?: 'jpg');
        $newName = 'u' . $this->userId() . '_' . bin2hex(random_bytes(8)) . '.' . $ext;
        $file->move($dir, $newName);

        $this->deleteLocalAvatar((string) ($this->user()['photo'] ?? ''));

        $users = new UserModel();
        $users->update($this->userId(), ['photo' => '/uploads/avatars/' . $newName]);
        Notifier::profileUpdated($this->userId());

        return $this->success(UserModel::publicData($users->find($this->userId())), 'Profile photo updated');
    }

    /** DELETE /api/profile/photo */
    public function removePhoto()
    {
        $this->deleteLocalAvatar((string) ($this->user()['photo'] ?? ''));

        $users = new UserModel();
        $users->update($this->userId(), ['photo' => null]);
        Notifier::profileUpdated($this->userId());

        return $this->success(UserModel::publicData($users->find($this->userId())), 'Profile photo removed');
    }

    private function deleteLocalAvatar(string $photo): void
    {
        if (! str_starts_with($photo, '/uploads/avatars/')) {
            return;
        }
        $path = FCPATH . ltrim(str_replace('/', DIRECTORY_SEPARATOR, $photo), DIRECTORY_SEPARATOR);
        if (is_file($path)) {
            @unlink($path);
        }
    }
}

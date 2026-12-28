<?php

namespace App\Controllers\Api;

class Notifications extends BaseApi
{
    /**
     * GET /api/notifications
     * Optional query param: ?category=orders|offers|account
     */
    public function index()
    {
        $db       = db_connect();
        $uid      = $this->userId();
        $category = strtolower(trim((string) $this->request->getGet('category')));

        $sql = "
            SELECT
                n.id,
                n.user_id,
                n.category,
                n.type,
                n.title,
                n.body,
                n.action_route,
                n.meta_json,
                n.created_at,
                CASE
                    WHEN n.user_id IS NULL THEN IF(nr.read_at IS NOT NULL, 1, 0)
                    ELSE n.is_read
                END AS resolved_read
            FROM notifications n
            LEFT JOIN notification_reads nr
                ON nr.notification_id = n.id AND nr.user_id = ?
            WHERE (n.user_id = ? OR n.user_id IS NULL)
              AND (nr.is_dismissed IS NULL OR nr.is_dismissed = 0)
        ";
        $params = [$uid, $uid];

        if (in_array($category, ['orders', 'offers', 'payments', 'products', 'support', 'account'], true)) {
            $sql     .= ' AND n.category = ?';
            $params[] = $category;
        }

        $sql .= ' ORDER BY n.id DESC LIMIT 100';

        $rows = $db->query($sql, $params)->getResultArray();

        $items       = [];
        $unreadCount = 0;

        foreach ($rows as $row) {
            $isRead = (int) $row['resolved_read'] === 1;
            if (! $isRead) {
                $unreadCount++;
            }

            $meta = null;
            if (! empty($row['meta_json'])) {
                $decoded = json_decode((string) $row['meta_json'], true);
                if (is_array($decoded)) {
                    $meta = $decoded;
                }
            }

            $items[] = [
                'id'           => (int) $row['id'],
                'category'     => $row['category'],
                'type'         => $row['type'],
                'title'        => $row['title'],
                'body'         => $row['body'],
                'action_route' => $row['action_route'],
                'meta'         => $meta,
                'is_read'      => $isRead,
                'is_broadcast' => $row['user_id'] === null,
                'created_at'   => $row['created_at'] ? date('c', strtotime((string) $row['created_at'])) : null,
            ];
        }

        return $this->success([
            'items'        => $items,
            'unread_count' => $unreadCount,
        ]);
    }

    /** POST /api/notifications/(:num)/read */
    public function markRead(int $id)
    {
        $db  = db_connect();
        $uid = $this->userId();

        $row = $db->table('notifications')->where('id', $id)->get()->getRowArray();
        if (! $row || ($row['user_id'] !== null && (int) $row['user_id'] !== $uid)) {
            return $this->error('Notification not found', 404);
        }

        if ($row['user_id'] === null) {
            $this->upsertBroadcastState($id, $uid, ['read_at' => date('Y-m-d H:i:s')]);
        } else {
            $db->table('notifications')
                ->where('id', $id)
                ->where('user_id', $uid)
                ->update(['is_read' => 1]);
        }

        return $this->success(null, 'Marked as read');
    }

    /** POST /api/notifications/read-all */
    public function markAllRead()
    {
        $db  = db_connect();
        $uid = $this->userId();
        $now = date('Y-m-d H:i:s');

        $db->table('notifications')
            ->where('user_id', $uid)
            ->where('is_read', 0)
            ->update(['is_read' => 1]);

        $broadcasts = $db->table('notifications')
            ->select('id')
            ->where('user_id IS NULL', null, false)
            ->get()
            ->getResultArray();

        foreach ($broadcasts as $b) {
            $this->upsertBroadcastState((int) $b['id'], $uid, ['read_at' => $now]);
        }

        return $this->success(null, 'All notifications marked as read');
    }

    /** DELETE /api/notifications/(:num) */
    public function delete(int $id)
    {
        $db  = db_connect();
        $uid = $this->userId();

        $row = $db->table('notifications')->where('id', $id)->get()->getRowArray();
        if (! $row || ($row['user_id'] !== null && (int) $row['user_id'] !== $uid)) {
            return $this->error('Notification not found', 404);
        }

        if ($row['user_id'] === null) {
            $this->upsertBroadcastState($id, $uid, [
                'is_dismissed' => 1,
                'read_at'      => date('Y-m-d H:i:s'),
            ]);
        } else {
            $db->table('notifications')
                ->where('id', $id)
                ->where('user_id', $uid)
                ->delete();
        }

        return $this->success(null, 'Notification removed');
    }

    private function upsertBroadcastState(int $notificationId, int $userId, array $fields): void
    {
        $db       = db_connect();
        $existing = $db->table('notification_reads')
            ->where(['notification_id' => $notificationId, 'user_id' => $userId])
            ->get()
            ->getRowArray();

        if ($existing) {
            $db->table('notification_reads')
                ->where('id', (int) $existing['id'])
                ->update($fields);
        } else {
            $db->table('notification_reads')->insert(array_merge([
                'notification_id' => $notificationId,
                'user_id'         => $userId,
                'is_dismissed'    => 0,
                'read_at'         => null,
            ], $fields));
        }
    }
}

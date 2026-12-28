class AppNotification {
  final int id;
  final String category; // orders | offers | account
  final String type;
  final String title;
  final String body;
  final String? actionRoute;
  final Map<String, dynamic>? meta;
  final bool isRead;
  final bool isBroadcast;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.category,
    required this.type,
    required this.title,
    required this.body,
    this.actionRoute,
    this.meta,
    required this.isRead,
    this.isBroadcast = false,
    required this.createdAt,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    category: category,
    type: type,
    title: title,
    body: body,
    actionRoute: actionRoute,
    meta: meta,
    isRead: isRead ?? this.isRead,
    isBroadcast: isBroadcast,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: (j['id'] as num).toInt(),
    category: (j['category'] as String?) ?? 'offers',
    type: (j['type'] as String?) ?? '',
    title: (j['title'] as String?) ?? '',
    body: (j['body'] as String?) ?? '',
    actionRoute: j['action_route'] as String?,
    meta: j['meta'] is Map
        ? Map<String, dynamic>.from(j['meta'] as Map)
        : null,
    isRead: j['is_read'] == true || j['is_read'] == 1,
    isBroadcast: j['is_broadcast'] == true || j['is_broadcast'] == 1,
    createdAt: j['created_at'] != null
        ? DateTime.tryParse(j['created_at'] as String)?.toLocal() ??
              DateTime.now()
        : DateTime.now(),
  );
}

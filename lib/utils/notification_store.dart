import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/app_notification.dart';
import 'package:flutter_application_1/services/api_service.dart';

/// Shared Notification Centre state for HomePage, Drawer, and NotificationsPage.
class NotificationStore extends ChangeNotifier {
  NotificationStore._();
  static final NotificationStore instance = NotificationStore._();

  final ApiService _api = ApiService.instance;
  final List<AppNotification> _items = [];
  bool _loading = false;
  String? _error;

  List<AppNotification> get items => List.unmodifiable(_items);
  bool get isLoading => _loading;
  String? get error => _error;
  int get unreadCount => _items.where((n) => !n.isRead).length;

  int unreadCountFor(String category) =>
      _items.where((n) => n.category == category && !n.isRead).length;

  List<AppNotification> byCategory(String? category) {
    if (category == null || category == 'all') return items;
    return _items.where((n) => n.category == category).toList();
  }

  void reset() {
    _items.clear();
    _error = null;
    _loading = false;
    notifyListeners();
  }

  Future<void> loadFromServer({bool silent = false}) async {
    if (!_api.isLoggedIn) return;
    if (!silent) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final data = await _api.getNotifications();
      final raw = (data['items'] as List?) ?? const [];
      _items
        ..clear()
        ..addAll(
          raw.map(
            (e) => AppNotification.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          ),
        );
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = "Couldn't load notifications.";
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int id) async {
    final index = _items.indexWhere((n) => n.id == id);
    if (index == -1 || _items[index].isRead) return;

    final previous = _items[index];
    _items[index] = previous.copyWith(isRead: true);
    notifyListeners();

    try {
      if (_api.isLoggedIn) {
        await _api.markNotificationRead(id);
      }
    } catch (_) {
      // Keep UI responsive; next refresh will reconcile if offline.
    }
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;

    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    notifyListeners();

    try {
      if (_api.isLoggedIn) {
        await _api.markAllNotificationsRead();
      }
    } catch (_) {}
  }

  Future<void> dismiss(int id) async {
    final index = _items.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final removed = _items.removeAt(index);
    notifyListeners();

    try {
      if (_api.isLoggedIn) {
        await _api.deleteNotification(id);
      }
    } catch (_) {
      _items.insert(index.clamp(0, _items.length), removed);
      notifyListeners();
    }
  }
}

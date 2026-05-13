import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  final SocketService _socket = SocketService();
  
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _loading = false;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get loading => _loading;

  NotificationProvider() {
    _socket.notifications.listen((data) {
      final newNotification = NotificationModel.fromJson(data);
      _notifications.insert(0, newNotification);
      _unreadCount++;
      notifyListeners();
    });
  }

  Future<void> fetchNotifications() async {
    _loading = true;
    notifyListeners();
    try {
      _notifications = await _service.getNotifications();
      _unreadCount = _notifications.where((n) => !n.viewed).length;
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> markAsViewed(String id) async {
    try {
      await _service.markAsViewed(id);
      final index = _notifications.indexWhere((n) => n.notificationId == id);
      if (index != -1 && !_notifications[index].viewed) {
        _notifications[index] = _notifications[index].copyWith(viewed: true);
        if (_unreadCount > 0) _unreadCount--;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking notification as viewed: $e');
    }
  }
}

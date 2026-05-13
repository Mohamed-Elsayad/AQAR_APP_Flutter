import '../config/app_config.dart';
import '../models/notification_model.dart';
import 'api_service.dart';

class NotificationService {
  final ApiService _api = ApiService();

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _api.get(AppConfig.notifications);
    // API returns: {success: true, data: {unreadCount: N, notifications: [...]}}
    final dynamic rawData = response.data;
    List data;
    if (rawData is List) {
      data = rawData;
    } else if (rawData is Map && rawData['data'] is Map) {
      data = (rawData['data']['notifications'] as List?) ?? [];
    } else if (rawData is Map && rawData['notifications'] is List) {
      data = rawData['notifications'];
    } else {
      data = [];
    }
    return data.map((e) => NotificationModel.fromJson(e)).toList();
  }

  Future<NotificationModel> getNotificationById(String id) async {
    final response = await _api.get('${AppConfig.notifications}/$id');
    final rawData = response.data;
    final json = (rawData is Map && rawData['data'] != null) ? rawData['data'] : rawData;
    return NotificationModel.fromJson(json);
  }

  Future<void> markAsViewed(String id) async {
    await _api.put('${AppConfig.notifications}/$id');
  }
}

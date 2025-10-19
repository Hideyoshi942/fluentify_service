import 'package:dio/dio.dart';
import '../../../config/http_client.dart';
import '../../../config/configuration.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final Dio _client = notificationServiceClient;

  Future<int> getUnreadCount() async {
    final resp = await _client.get(ApiConfig.getCountNotificationUnread);
    final data = resp.data;
    if (data is Map<String, dynamic>) {
      final result = data['result'];
      if (result is int) return result;
      if (result is num) return result.toInt();
      final parsed = int.tryParse(result?.toString() ?? '0');
      return parsed ?? 0;
    }
    if (data is int) return data;
    if (data is num) return data.toInt();
    return 0;
  }

  Future<List<Map<String, dynamic>>> getUserNotifications({
    int page = 0,
    int size = 10,
  }) async {
    final resp = await _client.get(
      ApiConfig.getAllNotificationUser,
      queryParameters: {'page': page, 'size': size},
    );
    final data = resp.data;
    if (data is Map<String, dynamic>) {
      final dynamic wrapped = data['result'] ?? data;
      if (wrapped is Map<String, dynamic>) {
        final content = wrapped['content'];
        if (content is List) {
          return content
              .whereType<Map>()
              .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      if (wrapped is List) {
        return wrapped
            .whereType<Map>()
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    if (data is List) {
      return data
          .whereType<Map>()
          .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  Future<void> markRead(String notificationId) async {
    // BE: POST /notification/read/{id}
    await _client.post('${ApiConfig.markReadNotification}/$notificationId');
  }

  Future<void> markAllRead() async {
    await _client.post(ApiConfig.markReadNotification, data: {'all': true});
  }

  Future<List<Map<String, dynamic>>> getUnreadNotifications({
    int page = 0,
    int size = 10,
  }) async {
    final resp = await _client.get(
      ApiConfig.getNotificationUnread,
      queryParameters: {'page': page, 'size': size},
    );
    final data = resp.data;
    if (data is Map<String, dynamic>) {
      final dynamic wrapped = data['result'] ?? data;
      if (wrapped is Map<String, dynamic>) {
        final content = wrapped['content'];
        if (content is List) {
          return content
              .whereType<Map>()
              .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      if (wrapped is List) {
        return wrapped
            .whereType<Map>()
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    return [];
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/notifications/data/models/notification_model.dart';

class NotificationRepository {
  Future<List<NotificationModel>> fetchNotifications() async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await http.get(
      Uri.parse(ApiUrl.getNotifications),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonMap = jsonDecode(response.body);
      if (jsonMap['success'] == true) {
        final notifications = jsonMap['notifications'] as List;
        return notifications.map((e) => NotificationModel.fromJson(e)).toList();
      }
    }
    throw Exception('Failed to load notifications');
  }

  Future<void> markAsRead(String id) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await http.patch(
      Uri.parse(ApiUrl.markNotificationAsRead(id)),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to mark notification as read');
    }
  }

  Future<void> markAllAsRead() async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await http.patch(
      Uri.parse(ApiUrl.markAllNotificationsAsRead),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to mark all notifications as read');
    }
  }
}

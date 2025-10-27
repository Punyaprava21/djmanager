import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';

class NotificationsService {
  Future<List<Map<String, dynamic>>> fetchNotifications({String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print("📝 Fetch notifications response: $data");

      if (response.statusCode == 200) {
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else {
          print("⚠️ Unexpected data format, returning empty list");
          return [];
        }
      } else {
        final message = data['message'] ?? 'Failed to fetch notifications';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching notifications: $e");
      throw Exception('Error fetching notifications: $e');
    }
  }

  // Optional: Add a method to mark a notification as read
  Future<void> markAsRead(int notificationId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notifications/$notificationId/read'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        final message = data['message'] ?? 'Failed to mark notification as read';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error marking notification as read: $e");
      throw Exception('Error marking notification as read: $e');
    }
  }
}
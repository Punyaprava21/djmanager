import 'package:djmanager/manager/services/notifications/notifications_service.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:get/get.dart';

class NotificationsController extends GetxController {
  final NotificationsService _service = NotificationsService();
  final notifications = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      final data = await _service.fetchNotifications();
      notifications.assignAll(data);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Token not available. Please login again.');
        return;
      }
      await _service.markAsRead(notificationId, token);
      // Update the notification's is_read status locally
      final index = notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        notifications[index] = {
          ...notifications[index],
          'is_read': '1',
        };
        notifications.refresh(); 
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to mark notification as read: $e');
    }
  }
}
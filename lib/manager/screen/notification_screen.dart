import 'package:djmanager/manager/controller/notifications_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationsController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 2,
      ),
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : controller.notifications.isEmpty
            ? _buildEmptyState(isDarkMode)
            : ListView.builder(
                itemCount: controller.notifications.length,
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final n = controller.notifications[index];
                  return _buildNotificationItem(
                    n,
                    isDarkMode,
                    index,
                    context,
                    controller,
                  );
                },
              ),
      ),
    );
  }

  /// Empty State
  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off,
            size: 60,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            'No Notifications',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You’re all caught up!',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Notification Item
  Widget _buildNotificationItem(
    Map<String, dynamic> notification,
    bool isDarkMode,
    int index,
    BuildContext context,
    NotificationsController controller,
  ) {
    final isRead = notification['is_read'] == '1';
    final message = notification['message'] as String? ?? 'No Message';
    final isExpense = message.toLowerCase().contains('expense');
    final icon = isExpense ? Icons.account_balance_wallet : Icons.event;
    final iconColor = isExpense ? Colors.redAccent : Colors.blueAccent;

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 100),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(20 * (1 - value), 0),
            child: GestureDetector(
              // onTap: () {
              //   if (!isRead) {
              //     controller.markAsRead(notification['id']);
              //   }
              //   ScaffoldMessenger.of(context).showSnackBar(
              //     SnackBar(
              //       content: Text('Tapped: $message'),
              //       duration: const Duration(seconds: 2),
              //     ),
              //   );
              // },
              child: Card(
                color: isDarkMode
                    ? (isRead ? Colors.grey[850] : Colors.grey[800])
                    : (isRead ? Colors.white : Colors.white70),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  title: Text(
                    message,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    notification['time_ago']?.toString() ?? 'Just now',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

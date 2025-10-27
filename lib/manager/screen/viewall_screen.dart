import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:djmanager/manager/controller/dashboard_controller.dart';
import 'package:djmanager/manager/screen/activitydetail_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class ViewallScreen extends StatelessWidget {
  const ViewallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.find<DashboardController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'All Recent Activities',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 2,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          );
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.errorMessage.value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchDashboard(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final activities = List<Map<String, dynamic>>.from(
          controller.dashboardData['recent_activities'] ?? [],
        );

        if (activities.isEmpty) {
          return Center(
            child: Text(
              'No recent activities',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[900] : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: activities.asMap().entries.map((entry) {
                final index = entry.key;
                final activity = entry.value;
                final activityName =
                    activity['activity_name']?.toString() ?? 'Unknown Activity';
                final timeAgo = activity['time_ago']?.toString() ?? 'Just now';
                final isBooking = activityName.toLowerCase().contains(
                  'booking',
                );
                final isExpense = activityName.toLowerCase().contains(
                  'expense',
                );
                final icon = isBooking
                    ? Icons.event
                    : isExpense
                    ? Icons.account_balance_wallet
                    : Icons.visibility;
                final color = isBooking
                    ? Colors.green
                    : isExpense
                    ? Colors.red
                    : Colors.blue;

                return Column(
                  children: [
                    _activityTile(
                      title: activityName,
                      subtitle: activityName,
                      time: timeAgo,
                      icon: icon,
                      color: color,
                      activityId: activity['id']?.toString() ?? '',
                      isDarkMode: isDarkMode,
                      theme: theme,
                    ),
                    if (index < activities.length - 1) const Divider(height: 0),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      }),
    );
  }

  Widget _activityTile({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
    required String activityId,
    required bool isDarkMode,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: () {
        Get.to(
          () => ActivityDetailScreen(
            title: title,
            subtitle: subtitle,
            time: time,
          ),
        );
      },
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDarkMode ? Colors.white : Colors.black87,
            overflow: TextOverflow.ellipsis
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            overflow: TextOverflow.ellipsis
          ),
        ),
        trailing: Text(
          time,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
        ),
      ),
    );
  }
}

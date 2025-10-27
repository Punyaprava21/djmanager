import 'package:djmanager/manager/controller/dashboard_controller.dart';
import 'package:djmanager/manager/controller/notifications_controller.dart';
import 'package:djmanager/manager/screen/activitydetail_screen.dart';
import 'package:djmanager/manager/screen/addbooking_screen.dart';
import 'package:djmanager/manager/screen/addexpense_screen.dart';
import 'package:djmanager/manager/screen/attendance_screen.dart';
import 'package:djmanager/manager/screen/booking_screen.dart';
import 'package:djmanager/manager/screen/expense_screen.dart';
import 'package:djmanager/manager/screen/notification_screen.dart';
import 'package:djmanager/manager/screen/salaryslip_screen.dart';
import 'package:djmanager/manager/screen/staff_screen.dart';
import 'package:djmanager/manager/screen/todaysbooking_screen.dart'
    hide AddBookingScreen;
import 'package:djmanager/manager/screen/viewall_screen.dart';
import 'package:djmanager/manager/widget/metriccard.dart';
import 'package:djmanager/manager/widget/quickactioncard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class ManagerDashboardView extends StatelessWidget {
  final String username;
  final String profilePhotoUrl;

  const ManagerDashboardView({
    super.key,
    required this.username,
    required this.profilePhotoUrl,
  });

  @override
  Widget build(BuildContext context) {
    Get.put(DashboardController());
    Get.put(NotificationsController());
    final dashboardController = Get.find<DashboardController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 18,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.check_circle_outline, size: 22),
                color: isDarkMode ? Colors.white : Colors.black,
                onPressed: () => Get.to(() => const AttendanceScreen()),
              ),
              const SizedBox(width: 5),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, size: 22),
                    color: isDarkMode ? Colors.white : Colors.black,
                    onPressed: () => Get.to(() => const NotificationScreen()),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Obx(() {
                      final controller = Get.find<NotificationsController>();
                      final unreadCount = controller.notifications
                          .where((n) => n['is_read'] == '0')
                          .length;
                      if (unreadCount == 0) return const SizedBox();
                      return Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDarkMode
                                ? Colors.grey[900]!
                                : Colors.white,
                            width: 1.5,
                          ),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (dashboardController.isLoading.value) {
          return _buildShimmerEffect(isDarkMode, theme);
        }
        if (dashboardController.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dashboardController.errorMessage.value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => dashboardController.fetchDashboard(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final data = dashboardController.dashboardData;
        final totalBookings = data['total_bookings']?.toString() ?? '0';
        final pendingAmount = '₹${data['pending_amount'] ?? '0.00'}';
        final monthlyExpenses = '₹${data['monthly_expenses'] ?? '0.00'}';
        final staffPresent =
            '${data['staff_present'] ?? 0}/${data['total_staff'] ?? 0}';
        final recentActivities = List<Map<String, dynamic>>.from(
          data['recent_activities'] ?? [],
        ).take(5).toList(); // Limit to 5 activities

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(isDarkMode, theme),
              const SizedBox(height: 16),
              _buildKeyMetricsSection(
                isDarkMode,
                theme,
                totalBookings,
                pendingAmount,
                monthlyExpenses,
                staffPresent,
              ),
              const SizedBox(height: 18),
              _buildQuickActionsSection(isDarkMode, theme),
              const SizedBox(height: 16),
              _buildRecentActivitiesSection(
                isDarkMode,
                theme,
                recentActivities,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildShimmerEffect(bool isDarkMode, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Shimmer.fromColors(
        baseColor: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
        highlightColor: isDarkMode ? Colors.grey[700]! : Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 30, backgroundColor: Colors.grey[300]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 150,
                          height: 16,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 200,
                          height: 12,
                          color: Colors.grey[300],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(width: 100, height: 16, color: Colors.grey[300]),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: List.generate(4, (index) => _buildMetricCardShimmer()),
            ),
            const SizedBox(height: 18),
            Container(width: 120, height: 16, color: Colors.grey[300]),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
              children: List.generate(
                4,
                (index) => _buildQuickActionCardShimmer(),
              ),
            ),
            const SizedBox(height: 16),
            Container(width: 140, height: 16, color: Colors.grey[300]),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: List.generate(
                  5,
                  (index) => _buildActivityTileShimmer(index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCardShimmer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 80, height: 14, color: Colors.grey[300]),
          const SizedBox(height: 8),
          Container(width: 60, height: 20, color: Colors.grey[300]),
          const SizedBox(height: 8),
          Container(width: 100, height: 12, color: Colors.grey[300]),
        ],
      ),
    );
  }

  Widget _buildQuickActionCardShimmer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 40, height: 40, color: Colors.grey[300]),
          const SizedBox(height: 8),
          Container(width: 60, height: 12, color: Colors.grey[300]),
        ],
      ),
    );
  }

  Widget _buildActivityTileShimmer(int index) {
    return Column(
      children: [
        ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: CircleAvatar(radius: 18, backgroundColor: Colors.grey[300]),
          title: Container(width: 150, height: 14, color: Colors.grey[300]),
          subtitle: Container(width: 100, height: 12, color: Colors.grey[300]),
          trailing: Container(width: 60, height: 12, color: Colors.grey[300]),
        ),
        if (index < 4) const Divider(height: 0),
      ],
    );
  }

  Widget _buildWelcomeSection(bool isDarkMode, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.transparent,
            child: Image.asset(
              'assets/images/bhadra.png',
              height: 60,
              width: 60,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back, $username !',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rock the events with your business overview',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyMetricsSection(
    bool isDarkMode,
    ThemeData theme,
    String totalBookings,
    String pendingAmount,
    String monthlyExpenses,
    String staffPresent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDarkMode ? Colors.white : Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            MetricCard(
              title: 'Total Bookings',
              value: totalBookings,
              subtitle: 'This month',
              icon: Icons.event,
              color: Colors.green[600]!,
              onTap: () => Get.to(() => BookingScreen()),
            ),
            MetricCard(
              title: 'Pending Amount',
              value: pendingAmount,
              subtitle: 'To be collected',
              icon: Icons.payment,
              color: Colors.orange[600]!,
              onTap: () =>
                  Get.to(() => BookingScreen(initialFilter: 'Pending')),
            ),
            MetricCard(
              title: 'Monthly Expenses',
              value: monthlyExpenses,
              subtitle: 'This month',
              icon: Icons.receipt,
              color: Colors.red[600]!,
              onTap: () => Get.to(() => ExpenseScreen()),
            ),
            MetricCard(
              title: 'Staff Present',
              value: staffPresent,
              subtitle: 'Today',
              icon: Icons.people,
              color: theme.colorScheme.primary,
              onTap: () => Get.to(() => StaffScreen()),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection(bool isDarkMode, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDarkMode ? Colors.white : Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1,
          children: [
            QuickActionCard(
              title: 'Add Booking',
              icon: Icons.add_circle,
              onTap: () => Get.to(() => AddBookingScreen()),
              color: Colors.redAccent,
            ),
            QuickActionCard(
              title: 'Add Expense',
              icon: Icons.receipt_long,
              onTap: () => Get.to(() => AddExpenseScreen()),
              color: Colors.redAccent,
            ),
            QuickActionCard(
              title: 'Salary Slip',
              icon: Icons.payments_rounded,
              onTap: () => Get.to(() => ManagerSalaryslipScreen()),
              color: Colors.redAccent,
            ),
            QuickActionCard(
              title: 'Today\'s Booking',
              icon: Icons.description,
              onTap: () => Get.to(() => TodaysbookingScreen()),
              color: Colors.redAccent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivitiesSection(
    bool isDarkMode,
    ThemeData theme,
    List<Map<String, dynamic>> activities,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activities',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const ViewallScreen()),
              child: Container(
                width: 80,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'View All',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildRecentActivities(isDarkMode, theme, activities),
      ],
    );
  }

  Widget _buildRecentActivities(
    bool isDarkMode,
    ThemeData theme,
    List<Map<String, dynamic>> activities,
  ) {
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

    return Container(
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
          final isBooking = activityName.toLowerCase().contains('booking');
          final isExpense = activityName.toLowerCase().contains('expense');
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
            overflow: TextOverflow.ellipsis,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            overflow: TextOverflow.ellipsis,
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

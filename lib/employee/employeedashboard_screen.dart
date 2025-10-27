import 'package:djmanager/employee/controller/employeedashboard_ontroller.dart';
import 'package:djmanager/employee/employeerecentactivitydetail_screen.dart';
import 'package:djmanager/employee/employeesetting/employeesetting_screen.dart';
import 'package:djmanager/employee/viewallactivities_screen.dart';
import 'package:djmanager/manager/screen/addexpense_screen.dart';
import 'package:djmanager/manager/screen/attendance_screen.dart';
import 'package:djmanager/manager/screen/feedback_screen.dart';
import 'package:djmanager/manager/screen/salaryslip_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class EmployeedashboardScreen extends StatelessWidget {
  final String username;
  final String profilePhotoUrl;

  const EmployeedashboardScreen({
    super.key,
    required this.username,
    required this.profilePhotoUrl,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EmployeeDashboardController());
    controller.updateUserDetails(username, profilePhotoUrl);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(
              Icons.menu,
              color: isDarkMode ? Colors.white : Colors.black87,
              size: 24,
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          'Employee Dashboard',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 0.5,
        actions: [
          // Obx(
          //   () => Stack(
          //     children: [
          //       IconButton(
          //         icon: Icon(
          //           Icons.notifications,
          //           size: 20,
          //           color: isDarkMode ? Colors.white : Colors.black87,
          //         ),
          //         onPressed: () {
          //           Get.to(() => const NotificationoneScreen());
          //         },
          //       ),
          //       if (controller.notificationCount.value > 0)
          //         Positioned(
          //           right: 8,
          //           top: 8,
          //           child: Container(
          //             padding: const EdgeInsets.all(2),
          //             decoration: BoxDecoration(
          //               color: Colors.red,
          //               borderRadius: BorderRadius.circular(10),
          //             ),
          //             constraints: const BoxConstraints(
          //               minWidth: 16,
          //               minHeight: 16,
          //             ),
          //             // child: Text(
          //             //   '${controller.notificationCount.value}',
          //             //   style: const TextStyle(
          //             //     color: Colors.white,
          //             //     fontSize: 10,
          //             //     fontWeight: FontWeight.bold,
          //             //   ),
          //             //   textAlign: TextAlign.center,
          //             // ),
          //           ),
          //         ),
          //     ],
          //   ),
          // ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.redAccent, Colors.red[900]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: Image.asset(
                        'assets/images/bhadra.png',
                        height: 60,
                        width: 60,
                        fit: BoxFit.contain,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Welcome, ${controller.username.value}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.settings,
              title: 'Settings',
              onTap: () {
                Get.to(() => ProfileSettingsScreen());
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.feedback,
              title: 'Feedback',
              onTap: () {
                Get.to(() => FeedbackScreen());
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.logout,
              title: 'Logout',
              onTap: controller.logout,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(
              () => Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      isDarkMode ? Colors.grey[800]! : Colors.white,
                      isDarkMode ? Colors.grey[850]! : Colors.grey[100]!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.15)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.redAccent.withOpacity(0.2),
                      backgroundImage:
                          controller.profilePhotoUrl.value.isNotEmpty
                          ? NetworkImage(controller.profilePhotoUrl.value)
                          : null,
                      child: controller.profilePhotoUrl.value.isEmpty
                          ? Image.asset(
                              'assets/images/bhadra.png',
                              height: 40,
                              width: 40,
                              fit: BoxFit.contain,
                              color: isDarkMode
                                  ? Colors.redAccent
                                  : Colors.redAccent,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back, $username !',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDarkMode
                                  ? Colors.white
                                  : Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rock the events with your business overview',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: isDarkMode
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Text(
                'Today: ${controller.currentDateTime.value}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Key Actions",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Column(
              children: [
                _buildActionCard(
                  context,
                  title: 'Add Expense',
                  subtitle: 'Record your expenses',
                  icon: Icons.add_circle,
                  color: Colors.orange[600]!,
                  onTap: () => Get.to(() => AddExpenseScreen()),
                ),
                const SizedBox(height: 12),
                _buildActionCard(
                  context,
                  title: 'Salary Slip',
                  subtitle: 'View your slips',
                  icon: Icons.receipt_long,
                  color: Colors.green[600]!,
                  onTap: () {
                    Get.to(() => ManagerSalaryslipScreen());
                  },
                ),
                const SizedBox(height: 12),
                _buildActionCard(
                  context,
                  title: 'Attendance',
                  subtitle: 'Check in & out',
                  icon: Icons.calendar_today,
                  color: Colors.blue[600]!,
                  onTap: () => Get.to(() => const AttendanceScreen()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  "Recent Activities",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Get.to(
                      () => ViewallactivitiesScreen(
                        activities: controller.recentActivities
                            .map(
                              (activity) => {
                                'title': activity.activityName.split(' ')[0],
                                'subtitle': activity.activityName.substring(
                                  activity.activityName.indexOf(' ') + 1,
                                ),
                                'time': DateFormat(
                                  'MMM dd, yyyy, hh:mm a',
                                ).format(activity.createdAt.toLocal()),
                                'type':
                                    activity.activityName.contains('booking')
                                    ? 'booking'
                                    : activity.activityName.contains('expense')
                                    ? 'expense'
                                    : 'other',
                                'description':
                                    'Details for ${activity.activityName}',
                              },
                            )
                            .toList(),
                      ),
                    );
                  },
                  child: Container(
                    width: 80,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "View All",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(
              () => Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[850] : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.1)
                          : Colors.black12,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: controller.recentActivities.isEmpty
                    ? const Center(
                        child: Text(
                          'No recent activities available',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: controller.recentActivities.take(2).map((
                          activity,
                        ) {
                          return Column(
                            children: [
                              _buildTaskItem(
                                context,
                                title: activity.activityName,
                                time: DateFormat(
                                  'MMM dd, yyyy, hh:mm a',
                                ).format(activity.createdAt.toLocal()),
                                isCompleted: false,
                                onTap: () {
                                  Get.to(
                                    () => EmployeeRecentActivityDetailScreen(
                                      title: activity.activityName,
                                      time: DateFormat(
                                        'MMM dd, yyyy, hh:mm a',
                                      ).format(activity.createdAt.toLocal()),
                                    ),
                                  );
                                },
                              ),
                              if (controller.recentActivities.indexOf(
                                    activity,
                                  ) <
                                  1) // Only add divider for the first item
                                const Divider(height: 1, thickness: 0.5),
                            ],
                          );
                        }).toList(),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), Colors.transparent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.1)
                  : Colors.black12,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(
    BuildContext context, {
    required String title,
    required String time,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          isCompleted ? Icons.check_circle : Icons.circle_outlined,
          color: isCompleted ? Colors.green[600] : Colors.grey[400],
          size: 20,
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: isDarkMode ? Colors.white : Colors.black87,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          time,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(icon, color: isDarkMode ? Colors.white : Colors.black87),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      onTap: onTap,
    );
  }
}

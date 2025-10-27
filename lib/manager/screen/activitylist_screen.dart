
import 'package:djmanager/manager/screen/activitydetail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ActivityListScreen extends StatelessWidget {
  const ActivityListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recent Activities'),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => Get.to(
                  () => ActivityDetailScreen(
                    title: 'New Booking Added',
                    subtitle: 'Wedding A • Sep 15 • ₹15000',
                    time: '2h ago',
                  ),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.green.withOpacity(0.1),
                    child: Icon(Icons.event, color: Colors.green, size: 18),
                  ),
                  title: Text(
                    'New Booking Added',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Wedding A • Sep 15 • ₹15000',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  trailing: Text(
                    '2h ago',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ),
              Divider(height: 0),
              GestureDetector(
                onTap: () => Get.to(
                  () => ActivityDetailScreen(
                    title: 'Expense Recorded',
                    subtitle: 'Sound System • Sep 15 • ₹5000',
                    time: '5h ago',
                  ),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.red.withOpacity(0.1),
                    child: Icon(
                      Icons.account_balance_wallet,
                      color: Colors.red,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    'Expense Recorded',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Sound System • Sep 15 • ₹5000',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  trailing: Text(
                    '5h ago',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ),
              Divider(height: 0),
              GestureDetector(
                onTap: () => Get.to(
                  () => ActivityDetailScreen(
                    title: 'Check-in',
                    subtitle: 'Raj • 12:00 PM',
                    time: 'Today',
                  ),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    child: Icon(Icons.login, color: Colors.blue, size: 18),
                  ),
                  title: Text(
                    'Check-in',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Raj • 12:00 PM',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  trailing: Text(
                    'Today',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ),
              Divider(height: 0),
              GestureDetector(
                onTap: () => Get.to(
                  () => ActivityDetailScreen(
                    title: 'Check-out',
                    subtitle: 'Kiran • 11:45 AM',
                    time: 'Today',
                  ),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.orange.withOpacity(0.1),
                    child: Icon(Icons.logout, color: Colors.orange, size: 18),
                  ),
                  title: Text(
                    'Check-out',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Kiran • 11:45 AM',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  trailing: Text(
                    'Today',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

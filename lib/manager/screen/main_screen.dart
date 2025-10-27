import 'package:djmanager/manager/screen/booking_screen.dart';
import 'package:djmanager/manager/screen/dashboard_screen.dart';
import 'package:djmanager/manager/screen/expense_screen.dart';
import 'package:djmanager/manager/screen/profile_screen.dart';
import 'package:djmanager/manager/screen/staff_screen.dart';
import 'package:djmanager/manager/widget/custombottomnav.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatelessWidget {
  final String username;
  final String profilePhotoUrl;

  MainScreen({
    super.key,
    required this.username,
    required this.profilePhotoUrl,
  });

  // Controller to hold current index
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);

  late final List<Widget> _screens = [
    ManagerDashboardView(username: username, profilePhotoUrl: profilePhotoUrl),
    BookingScreen(),
    ExpenseScreen(),
    StaffScreen(),

    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<int>(
        valueListenable: _currentIndexNotifier,
        builder: (context, currentIndex, child) {
          return _screens[currentIndex];
        },
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _currentIndexNotifier,
        builder: (context, currentIndex, child) {
          return CustomBottomNav(
            currentIndex: currentIndex,
            onTap: (index) {
              _currentIndexNotifier.value = index;
            },
          );
        },
      ),
    );
  }
}

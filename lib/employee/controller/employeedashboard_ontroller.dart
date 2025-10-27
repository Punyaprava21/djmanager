import 'package:djmanager/auth/login_screen.dart';
import 'package:djmanager/manager/models/recentactivities_model.dart';
import 'package:djmanager/manager/services/employeerecentactivities/employeerecentactivities.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class EmployeeDashboardController extends GetxController {
  final username = ''.obs;
  final profilePhotoUrl = ''.obs;
  var recentActivities = <Activity>[].obs;
  var currentDateTime = ''.obs;
  final Employeerecentactivities _activityService = Employeerecentactivities();

  void updateUserDetails(String newUsername, String newProfilePhotoUrl) {
    username.value = newUsername;
    profilePhotoUrl.value = newProfilePhotoUrl;
  }

  @override
  void onInit() async {
    super.onInit();
    _startTimeUpdate();
    await fetchRecentActivities();
  }

  void logout() {
    username.value = '';
    profilePhotoUrl.value = '';
    Get.offAll(() => const LoginScreen()); // Adjusted to use widget directly
  }

  Future<void> fetchRecentActivities() async {
    try {
      final activities = await _activityService.fetchEmployeerecentactivities();
      recentActivities.assignAll(activities);
    } catch (e) {
      print('Error fetching recent activities: $e');
      Get.snackbar(
        'Error',
        'Failed to load recent activities: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _startTimeUpdate() {
    Timer.periodic(const Duration(seconds: 1), (timer) {
      currentDateTime.value = DateFormat('EEEE, MMMM dd, yyyy | hh:mm a')
          .format(
            DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30)),
          ); // IST is UTC+5:30
    });
  }
}

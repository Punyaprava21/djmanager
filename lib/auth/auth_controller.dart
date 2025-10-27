import 'package:djmanager/manager/services/token_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:djmanager/manager/services/authservice/loginservice.dart';
import 'package:djmanager/employee/employeedashboard_screen.dart';
import 'package:djmanager/manager/screen/main_screen.dart';

class AuthController extends GetxController {
  var role = ''.obs;
  var isLoading = false.obs;
  final LoginService _loginService = LoginService();
  final storage = GetStorage(); // ✅ Local storage
  
  var isPasswordHidden = true
      .obs; 

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }
  // Controllers for login inputs
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Error',
        'Email and Password cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    try {
      isLoading.value = true;

      // Call login API
      final response = await _loginService.login(email, password);

      // Extract user and token
      final user = response['user'] ?? {};
      final token = response['access_token'] ?? '';

      // Save token safely
      await TokenHelper.saveToken(token);

      // Save user safely
      await TokenHelper.saveUser({
        'name': user['name'] ?? '',
        'email': user['email'] ?? '',
        'role': user['role'] ?? '',
        'profile_photo': user['profile_photo'] ?? '',
      });

      // ✅ Save login state in GetStorage
      final username = user['name'] ?? 'DJ User';
      final profilePhotoUrl = user['profile_photo'] ?? '';
      role.value = (user['role'] ?? '').toLowerCase();

      storage.write('isLoggedIn', true);
      storage.write('username', username);
      storage.write('profilePhotoUrl', profilePhotoUrl);

      // Navigate based on role
      if (role.value == 'employee') {
        Get.offAll(
          () => EmployeedashboardScreen(
            username: username,
            profilePhotoUrl: profilePhotoUrl,
          ),
        );
      } else if (role.value == 'manager' || role.value == 'admin') {
        Get.offAll(
          () =>
              MainScreen(username: username, profilePhotoUrl: profilePhotoUrl),
        );
      } else {
        Get.snackbar(
          'Error',
          'Invalid role: ${role.value}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ Logout method
  void logout() {
    storage.erase(); // clears all saved values
    Get.offAllNamed('/login'); // or: Get.offAll(() => const LoginScreen());
  }
}

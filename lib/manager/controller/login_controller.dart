import 'package:djmanager/manager/services/authservice/loginservice.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  final LoginService _loginService = LoginService();

  RxMap<String, dynamic> userData = <String, dynamic>{}.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Error',
        'Email and Password cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;
      final response = await _loginService.login(email, password);

      if (response != null) {
        debugPrint('Login Response: $response');

        userData.value = response;
        Get.snackbar(
          'Success',
          'Login successful!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.offAllNamed(
          '/main',
          arguments: {
            'username': response['name'] ?? 'DJ User',
            'profilePhotoUrl': response['profilePhotoUrl'] ?? '',
          },
        );
      }
    } catch (e) {
      debugPrint('Login Error: $e');
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      Get.snackbar(
        'Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

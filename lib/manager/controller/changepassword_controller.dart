import 'package:djmanager/manager/services/changepassword/changepassword_service.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordController extends GetxController {
  final ChangepasswordService _passwordService = ChangepasswordService();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final obscureCurrentPassword = true.obs;
  final obscureNewPassword = true.obs;
  final obscureConfirmPassword = true.obs;

  final isLoading = false.obs;

  void togglePasswordVisibility(String field) {
    switch (field) {
      case 'current':
        obscureCurrentPassword.toggle();
        break;
      case 'new':
        obscureNewPassword.toggle();
        break;
      case 'confirm':
        obscureConfirmPassword.toggle();
        break;
    }
  }

  bool validateForm() {
    if (currentPasswordController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Current password cannot be empty',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
    if (newPasswordController.text.trim().length < 6) {
      Get.snackbar(
        'Error',
        'New password must be at least 6 characters',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
    if (newPasswordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      Get.snackbar(
        'Error',
        'Passwords do not match',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
    return true;
  }

  Future<void> savePassword() async {
    if (!validateForm()) return;

    try {
      isLoading.value = true;

      // ✅ Fetch token safely
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        print("❌ Token not found. Cannot call API.");
        Get.snackbar(
          'token not found',
          'pass token properly',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      print("🔑 Using token for change password: $token");

      await _passwordService.changePassword(
        token: token,
        currentPassword: currentPasswordController.text.trim(),
        newPassword: newPasswordController.text.trim(),
        newPasswordConfirmation: confirmPasswordController.text.trim(),
      );

      // Clear fields
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

      print("✅ Password changed successfully.");
      Get.back();
      Get.snackbar(
        'Success',
        'Password changed successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print("❌ Error while changing password: $e");
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
      print("⏳ Change password request finished.");
    }
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}

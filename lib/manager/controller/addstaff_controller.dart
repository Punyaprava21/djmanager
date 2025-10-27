import 'dart:io';
import 'package:djmanager/manager/controller/staff_controller.dart';
import 'package:djmanager/manager/screen/staff_screen.dart';
import 'package:djmanager/manager/services/staffservice/addstaff_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddStaffController extends GetxController {
  final AddstaffService _service = AddstaffService();

  // Form key
  final formKey = GlobalKey<FormState>();

  // Text controllers
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmationPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final dobController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final pincodeController = TextEditingController();
  final idNumberController = TextEditingController();
  final salaryController = TextEditingController();
  final remarksController = TextEditingController();

  // Dropdowns
  final gender = "".obs;
  final idProofType = "".obs;
  final designation = "".obs;
  final salaryType = "".obs;

  // Image
  final selectedImage = Rx<File?>(null);

  // Loading state
  final isLoading = false.obs;

  /// Pick image from gallery
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxHeight: 400,
      maxWidth: 400,
    );
    if (pickedFile != null) {
      selectedImage.value = File(pickedFile.path);
    }
  }

  /// Submit form and call API
  Future<void> submitStaff() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final response = await _service.addStaff(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        passwordConfirmation: confirmationPasswordController.text.trim(),
        phoneNo: phoneController.text.trim(),
        dob: _formatDob(dobController.text.trim()),
        gender: gender.value.toLowerCase(),
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        pincode: pincodeController.text.trim(),
        idProofType: idProofType.value,
        idProofNo: idNumberController.text.trim(),
        designation: designation.value,
        salary: double.tryParse(salaryController.text.trim()) ?? 0.0,
        profilePhoto: selectedImage.value,
      );

      // ✅ Show success snackbar
      Get.snackbar(
        "✅ Staff Added",
        response['message'] ?? "Staff added successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      clearForm();

      // ✅ Refresh staff list
      if (Get.isRegistered<StaffController>()) {
        final staffController = Get.find<StaffController>();
        await staffController.fetchStaffSummary();
      }

      // ✅ Navigate to StaffScreen automatically
      Get.offAll(() => StaffScreen()); // removes AddStaffScreen from stack
    } catch (e) {
      Get.snackbar(
        "❌ Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Convert DOB from dd/mm/yyyy to yyyy-mm-dd
  String _formatDob(String dob) {
    try {
      final parts = dob.split(RegExp(r'[/\-]'));
      if (parts.length != 3) return dob;
      return "${parts[2].padLeft(4, '0')}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}";
    } catch (_) {
      return dob;
    }
  }

  /// Reset form
  void clearForm() {
    nameController.clear();
    phoneController.clear();
    emailController.clear();
    dobController.clear();
    addressController.clear();
    cityController.clear();
    stateController.clear();
    pincodeController.clear();
    idNumberController.clear();
    salaryController.clear();
    remarksController.clear();
    gender.value = "";
    idProofType.value = "";
    designation.value = "";
    salaryType.value = "";
    selectedImage.value = null;
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    dobController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    idNumberController.dispose();
    salaryController.dispose();
    remarksController.dispose();
    super.onClose();
  }
}

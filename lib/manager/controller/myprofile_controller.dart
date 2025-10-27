import 'dart:io';
import 'package:djmanager/manager/services/myprofile/myprofile_service.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class MyprofileController extends GetxController {
  // Text controllers for profile fields
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  // Observables for non-editable fields
  var role = ''.obs;
  var designation = ''.obs;

  // Observable for loading state
  var isLoading = false.obs;

  // Observable for profile image
  var profileImage = Rx<File?>(null);

  // Service and picker instances
  final MyprofileService _profileService = MyprofileService();
  final ImagePicker _picker = ImagePicker();

  /// Fetch user profile from API or SharedPreferences
  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;

      // Check SharedPreferences first
      final cachedUser = await TokenHelper.getUser();
      print("Cached user: $cachedUser"); // Debug cached user
      if (cachedUser != null) {
        nameController.text = cachedUser['name'] ?? '';
        emailController.text = cachedUser['email'] ?? '';
        phoneController.text = cachedUser['phone_no'] ?? '';
        addressController.text = cachedUser['address'] ?? '';
        role.value = cachedUser['role'] ?? '';
        designation.value = cachedUser['designation'] ?? '';
        print("Loaded from SharedPreferences: $cachedUser");
      }

      // Fetch from API
      final token = await TokenHelper.getToken();
      print("Token: $token"); // Debug token
      if (token == null) {
        throw Exception("Token not found");
      }

      final profile = await _profileService.getUserProfile(token);
      print("API profile data: $profile"); // Debug API response

      if (profile != null) {
        nameController.text = profile['name'] ?? '';
        emailController.text = profile['email'] ?? '';
        phoneController.text = profile['phone_no'] ?? '';
        addressController.text = profile['address'] ?? '';
        role.value = profile['role'] ?? '';
        designation.value = profile['designation'] ?? '';
        // Save to SharedPreferences
        await TokenHelper.saveUser(profile);
        print("Saved to SharedPreferences: $profile");
      } else {
        throw Exception("No profile data received from API");
      }
    } catch (e) {
      print("Fetch error: $e"); // Debug error
      Get.snackbar(
        "Error",
        "Failed to fetch profile: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
      update(); // Force UI refresh
    }
  }

  /// Save profile to API and update SharedPreferences
  Future<void> saveProfile() async {
    try {
      isLoading.value = true;

      final token = await TokenHelper.getToken();
      print("Token for save: $token"); // Debug token
      if (token == null) {
        throw Exception("Token not found");
      } 

      // Basic validation
      if (nameController.text.trim().isEmpty) {
        throw Exception("Name is required");
      }
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(emailController.text)) {
        throw Exception("Invalid email format");
      }

      // Call updateProfile API
      final response = await _profileService.updateProfile(
        token: token,
        name: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        profilePhoto: profileImage.value,
      );
      print("Update response: $response"); // Debug API response

      // Update SharedPreferences
      final updatedUser = {
        'name': nameController.text,
        'email': emailController.text,
        'phone_no': phoneController.text,
        'address': addressController.text,
        'role': role.value,
        'designation': designation.value,
      };
      await TokenHelper.saveUser(updatedUser);
      print("Updated SharedPreferences: $updatedUser");

      Get.snackbar(
        "Success",
        "Profile updated successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      print("Save error: $e"); // Debug error
      Get.snackbar(
        "Error",
        "Failed to save profile: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
      update(); // Force UI refresh
    }
  }

  /// Pick image from gallery
  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        profileImage.value = File(image.path);
        print("Selected gallery image: ${image.path}"); // Debug image
      }
    } catch (e) {
      print("Gallery error: $e"); // Debug error
      Get.snackbar(
        "Error",
        "Failed to pick image: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  /// Pick image from camera
  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        profileImage.value = File(image.path);
        print("Selected camera image: ${image.path}"); // Debug image
      }
    } catch (e) {
      print("Camera error: $e"); // Debug error
      Get.snackbar(
        "Error",
        "Failed to pick image: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchProfile(); 
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
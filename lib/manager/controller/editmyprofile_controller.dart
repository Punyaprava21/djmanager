import 'dart:io';
import 'package:djmanager/manager/services/myprofile/myprofile_service.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditmyprofileController extends GetxController {
  // Service and picker instances
  final MyprofileService _profileService = MyprofileService();
  final ImagePicker _picker = ImagePicker();

  // Text controllers for editable profile fields
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  // Observable variables for profile data
  var role = ''.obs;
  var designation = ''.obs;
  var profileImage = Rx<File?>(null);
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  /// Fetch user profile from API or local storage
  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;

      // Try to get user data from local storage first
      final localUser = await TokenHelper.getUser();
      if (localUser != null) {
        nameController.text = localUser['name'] ?? '';
        emailController.text = localUser['email'] ?? '';
        phoneController.text = localUser['phone_no'] ?? '';
        addressController.text = localUser['address'] ?? '';
        role.value = localUser['role'] ?? '';
        designation.value = localUser['designation'] ?? '';
        if (localUser['profile_photo'] != null) {
          profileImage.value = File(localUser['profile_photo']);
        }
        print('Loaded from local storage: $localUser');
      }

      // Fetch from API using token
      final token = await TokenHelper.getToken();
      print('Token for fetch: $token');
      if (token == null || token.isEmpty) {
        throw Exception('No valid token found for API fetch');
      }

      final profile = await _profileService.getUserProfile(token);
      if (profile != null) {
        nameController.text = profile['name'] ?? '';
        emailController.text = profile['email'] ?? '';
        phoneController.text = profile['phone_no'] ?? '';
        addressController.text = profile['address'] ?? '';
        role.value = profile['role'] ?? '';
        designation.value = profile['designation'] ?? '';
        if (profile['profile_photo'] != null) {
          profileImage.value = File(profile['profile_photo']);
        }

        // Save updated user data to local storage
        await TokenHelper.saveUser(profile);
        print('Fetched from API: $profile');
      } else {
        throw Exception('No profile data received');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch profile: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
      print('Fetch profile error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick image from gallery
  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        profileImage.value = File(image.path);
        print('Selected image path: ${image.path}');
      } else {
        print('No image selected');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      print('Pick image error: $e');
    }
  }

  /// Pick image from camera
  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        profileImage.value = File(image.path);
        print('Selected image path: ${image.path}');
      } else {
        print('No image selected');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      print('Pick image error: $e');
    }
  }

  /// Save profile to API and local storage
 /// Save profile to API and local storage
Future<void> saveProfile() async {
  try {
    isLoading.value = true;

    // Validate inputs
    if (nameController.text.trim().isEmpty) {
      throw Exception('Name is required');
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(emailController.text)) {
      throw Exception('Invalid email format');
    }

    final token = await TokenHelper.getToken();
    print('🔑 Token for save: $token');
    if (token == null || token.isEmpty) {
      throw Exception('No valid token found');
    }

    // Update profile via API
    final response = await _profileService.updateProfile(
      token: token,
      name: nameController.text,
      email: emailController.text,
      phone: phoneController.text,
      profilePhoto: profileImage.value,
    );
    print('🌐 API response: $response');

    // Update local storage with API response
    final updatedData = {
      'name': response['name'] ?? nameController.text,
      'email': response['email'] ?? emailController.text,
      'phone_no': response['phone_no'] ?? phoneController.text,
      'address': response['address'] ?? addressController.text,
      'role': response['role'] ?? role.value,
      'designation': response['designation'] ?? designation.value,
      'profile_photo': response['profile_photo'] ?? profileImage.value?.path,
    };
    await TokenHelper.saveUser(updatedData);
    print('💾 Saved to local storage: $updatedData');

    // Navigate back
    Get.back();

    // Snackbar for UI
    Get.snackbar(
      'Success',
      'Profile updated successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );

    // ✅ Debug console success message
    print('✅ Profile updated successfully!');
  } catch (e) {
    Get.snackbar(
      'Error',
      'Failed to save profile: $e',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
    print('❌ Save profile error: $e');
  } finally {
    isLoading.value = false;
    print("⏳ Save profile request finished.");
  }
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
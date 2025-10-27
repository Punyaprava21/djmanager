import 'dart:io';

import 'package:djmanager/manager/services/myprofile/myprofile_service.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileController extends GetxController {
  final MyprofileService _profileService = MyprofileService();

  // Reactive variables for profile data
  var name = ''.obs;
  var email = ''.obs;
  var phone = ''.obs;
  var address = ''.obs;
  var profileImagePath = Rxn<String>();

  // Text controllers for editing
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  /// Fetch user profile from API or local storage
  Future<void> fetchUserProfile() async {
    try {
      isLoading.value = true;

      // Try to get user data from local storage first
      final localUser = await TokenHelper.getUser();
      if (localUser != null) {
        name.value = localUser['name'] ?? '';
        email.value = localUser['email'] ?? '';
        phone.value = localUser['phone_no'] ?? '';
        address.value = localUser['address'] ?? '';
        profileImagePath.value = localUser['profile_photo'];
        initializeControllers(localUser);
        print('Loaded from local storage: $localUser');
      }

      // Fetch from API using token
      final token = await TokenHelper.getToken();
      print('Token for fetch: $token');
      if (token == null || token.isEmpty) {
        throw Exception('No valid token found for API fetch');
      }

      final profileData = await _profileService.getUserProfile(token);
      if (profileData != null) {
        name.value = profileData['name'] ?? '';
        email.value = profileData['email'] ?? '';
        phone.value = profileData['phone_no'] ?? '';
        address.value = profileData['address'] ?? '';
        profileImagePath.value = profileData['profile_photo'];
        initializeControllers(profileData);

        // Save updated user data to local storage
        await TokenHelper.saveUser(profileData);
        print('Fetched from API: $profileData');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load profile: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      print('Fetch profile error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Initialize text controllers with profile data
  void initializeControllers(Map<String, dynamic> profileData) {
    nameController.text = profileData['name'] ?? '';
    emailController.text = profileData['email'] ?? '';
    phoneController.text = profileData['phone_no'] ?? '';
    addressController.text = profileData['address'] ?? '';
  }

  /// Pick profile image from gallery
  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        profileImagePath.value = pickedFile.path;
        print('Selected image path: ${profileImagePath.value}');
      } else {
        print('No image selected');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      print('Pick image error: $e');
    }
  }

  /// Save profile (update API and local storage)
  Future<void> saveProfile() async {
    try {
      isLoading.value = true;

      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("No valid token found");
      }

      final response = await MyprofileService().updateProfile(
        token: token,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        profilePhoto: profileImagePath.value != null
            ? File(profileImagePath.value!)
            : null,
      );

      Get.snackbar(
        "✅ Success",
        response['message'] ?? "Profile updated successfully",
      );

      // also save updated user in local storage
      await TokenHelper.saveUser(response['data']);
    } catch (e) {
      print("Save profile error: $e");
      Get.snackbar("❌ Error", e.toString());
    } finally {
      isLoading.value = false;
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

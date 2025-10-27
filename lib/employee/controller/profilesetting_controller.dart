import 'package:camera/camera.dart';
import 'package:djmanager/manager/models/employeeuser_model.dart';
import 'package:djmanager/manager/services/employeeprofile/employeeprofile_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EmployeeProfileController extends GetxController {
  var isLoading = false.obs;
  var statusMessage = ''.obs;
  var employeeProfile = Rxn<Employee>();
  var isCameraInitialized = false.obs;
  var isCapturing = false.obs;
  var countdown = 5.obs;
  CameraController? cameraController;
  XFile? _capturedImage;
  final ImagePicker _picker = ImagePicker();

  final EmployeeprofileService _profileService = EmployeeprofileService();

  @override
  void onInit() {
    super.onInit();
    initializeCamera();
    fetchEmployeeProfile();
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }

  Future<void> initializeCamera() async {
    try {
      isCameraInitialized.value = false;
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        statusMessage.value = 'No cameras available';
        return;
      }
      cameraController = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.medium,
      );
      await cameraController!.initialize();
      isCameraInitialized.value = true;
    } catch (e) {
      statusMessage.value = 'Camera initialization failed: $e';
      Get.snackbar(
        'Error',
        'Camera initialization failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> startCountdownAndCapture() async {
    if (!isCameraInitialized.value ||
        isCapturing.value ||
        cameraController == null)
      return;
    isCapturing.value = true;
    countdown.value = 5;

    try {
      while (countdown.value > 0) {
        await Future.delayed(const Duration(seconds: 1));
        countdown.value--;
      }
      final image = await cameraController!.takePicture();
      _capturedImage = image;
      Get.back();
    } catch (e) {
      statusMessage.value = 'Failed to capture photo: $e';
      Get.snackbar(
        'Error',
        'Failed to capture photo: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isCapturing.value = false;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        _capturedImage = pickedFile;
        statusMessage.value = 'Image selected successfully';
        Get.snackbar(
          'Success',
          'Image selected successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        statusMessage.value = 'No image selected';
      }
    } catch (e) {
      statusMessage.value = 'Failed to pick image: $e';
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  XFile? getCapturedImageFile() {
    return _capturedImage;
  }

  void clearCapturedImage() {
    _capturedImage = null;
  }

  Future<void> fetchEmployeeProfile() async {
    try {
      isLoading.value = true;
      final profile = await _profileService.fetchEmployeeProfile();
      employeeProfile.value = profile;
    } catch (e) {
      statusMessage.value = 'Failed to load profile: $e';
      Get.snackbar(
        'Error',
        'Failed to load profile: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editEmployeeProfile({
  required String name,
  String? phone,
  String? dob,
  String? gender,
  String? address,
  String? city,
  String? state,
  String? pincode,
  String? designation,
  int? salary,
  String? idProofType,
  String? idProofNo,
  XFile? profilePhoto,
}) async {
  try {
    isLoading.value = true;
    statusMessage.value = '';
    final response = await _profileService.editEmployeeProfile(
      name: name,
      phone: phone,
      dob: dob,
      gender: gender,
      address: address,
      city: city,
      state: state,
      pincode: pincode,
      designation: designation,
      salary: salary,
      idProofType: idProofType,
      idProofNo: idProofNo,
      profilePhoto: profilePhoto,
    );
    statusMessage.value = response['message'] ?? 'Profile updated successfully';
    employeeProfile.value = Employee.fromJson(
      response['user'] ?? employeeProfile.value!.toJson(),
    );
    print("📋 Updated profile: ${employeeProfile.value!.toJson()}");
  } catch (e) {
    statusMessage.value = 'Profile update failed: $e';
    Get.snackbar(
      'Error',
      'Profile update failed: $e',
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  } finally {
    isLoading.value = false;
  }
}
}

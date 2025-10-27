import 'dart:async';
import 'package:camera/camera.dart';
import 'package:djmanager/manager/services/checkincheckoutservice/chekincheckout_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ntp/ntp.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceController extends GetxController {
  var isLoading = false.obs;
  var statusMessage = ''.obs;
  var checkInTime = 'N/A'.obs;
  var checkOutTime = 'N/A'.obs;
  var workingHours = 'N/A'.obs;
  var currentAttendance = <String, dynamic>{}.obs;
  var attendanceHistory = <Map<String, dynamic>>[].obs;
  var isCameraInitialized = false.obs;
  var isCapturing = false.obs;
  var countdown = 5.obs;
  var currentTime = 'N/A'.obs;
  var currentLocation = {'latitude': 0.0, 'longitude': 0.0}.obs;
  var clientCheckInTime = Rxn<DateTime>();
  var clientCheckOutTime = Rxn<DateTime>();
  CameraController? cameraController;
  XFile? _capturedImage;
  DateTime? _capturedTime;
  Timer? _timeUpdateTimer;
  final ChekincheckoutService _service = ChekincheckoutService();

  @override
  void onInit() async {
    super.onInit();
    initializeCamera();
    fetchAttendanceHistory();
    _startTimeUpdate();
    // Load persisted client-side times
    clientCheckInTime.value = await getClientTime('client_check_in_time');
    clientCheckOutTime.value = await getClientTime('client_check_out_time');
  }

  @override
  void onClose() {
    _timeUpdateTimer?.cancel();
    cameraController?.dispose();
    cameraController = null;
    super.onClose();
  }

  /// Save client-side time to shared preferences
  Future<void> saveClientTime(String key, DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, time.toIso8601String());
  }

  /// Retrieve client-side time from shared preferences
  Future<DateTime?> getClientTime(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final timeString = prefs.getString(key);
    return timeString != null ? DateTime.parse(timeString) : null;
  }

  /// Start updating current time every second
  void _startTimeUpdate() {
    _timeUpdateTimer?.cancel();
    _timeUpdateTimer = Timer.periodic(const Duration(milliseconds: 1000), (
      timer,
    ) {
      currentTime.value = DateFormat(
        'hh:mm:ss a',
      ).format(DateTime.now().toLocal());
    });
  }

  /// Sync device time with NTP
  Future<void> syncDeviceTime() async {
    int maxRetries = 3;
    int retryCount = 0;
    while (retryCount < maxRetries) {
      try {
        DateTime ntpTime = await NTP.now();
        print('Synced NTP time: $ntpTime');
        _capturedTime = ntpTime.toUtc();
        return; // Success, exit loop
      } catch (e) {
        print('NTP sync error (attempt ${retryCount + 1}): $e');
        retryCount++;
        if (retryCount == maxRetries) {
          print(
            'NTP sync failed after $maxRetries attempts, using device time',
          );
          _capturedTime = DateTime.now().toUtc();
        }
        await Future.delayed(Duration(seconds: 1));
      }
    }
  }

  /// Initialize camera
  Future<void> initializeCamera() async {
    try {
      print('Starting camera initialization...');
      isCameraInitialized.value = false;

      final permissionStatus = await Permission.camera.request();
      if (permissionStatus.isDenied || permissionStatus.isPermanentlyDenied) {
        statusMessage.value = 'Camera permission denied';
        Get.snackbar(
          'Error',
          permissionStatus.isPermanentlyDenied
              ? 'Please enable camera permission in settings'
              : 'Please grant camera permission',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        if (permissionStatus.isPermanentlyDenied) await openAppSettings();
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        statusMessage.value = 'No cameras available';
        Get.snackbar(
          'Error',
          'No cameras available on this device',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      cameraController = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.low, // Fallback to low if veryLow is unavailable
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await cameraController!.initialize();
      await cameraController!.setFlashMode(FlashMode.off);
      await cameraController!.setFocusMode(FocusMode.auto);
      if (!cameraController!.value.isInitialized) {
        statusMessage.value = 'Camera failed to initialize';
        Get.snackbar(
          'Error',
          'Camera initialization failed',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      print('Camera initialized successfully');
      isCameraInitialized.value = true;
    } catch (e) {
      print('Camera initialization error: $e');
      statusMessage.value = 'Camera initialization failed';
      Get.snackbar(
        'Error',
        'Failed to initialize camera. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Fetch current location with retries
  Future<Map<String, double>?> getCurrentCoordinates() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        statusMessage.value = 'Location services are disabled';
        Get.snackbar(
          'Error',
          'Please enable location services in your device settings',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return null;
      }

      PermissionStatus permission = await Permission.locationWhenInUse
          .request();
      if (permission.isDenied) {
        Get.snackbar(
          'Error',
          'Please grant location permission to proceed',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return null;
      }
      if (permission.isPermanentlyDenied) {
        Get.snackbar(
          'Error',
          'Please enable location permission in app settings',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await openAppSettings();
        return null;
      }

      int maxRetries = 3;
      int retryCount = 0;
      while (retryCount < maxRetries) {
        try {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.best,
            timeLimit: const Duration(seconds: 15),
          );

          currentLocation.value = {
            'latitude': position.latitude,
            'longitude': position.longitude,
          };
          print('✅ Location fetched: ${currentLocation.value}');
          return currentLocation.value;
        } catch (e) {
          retryCount++;
          print('⚠️ Location fetch attempt $retryCount failed: $e');
          if (retryCount == maxRetries) {
            throw Exception(
              'Failed to fetch location after $maxRetries attempts: $e',
            );
          }
          await Future.delayed(const Duration(seconds: 3));
        }
      }
    } catch (e) {
      print('❌ Error fetching location: $e');
      Get.snackbar(
        'Error',
        'Unable to fetch location. Please ensure GPS is enabled and try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
    return null;
  }

  /// Start countdown and capture photo
  Future<void> startCountdownAndCapture() async {
    if (!isCameraInitialized.value ||
        isCapturing.value ||
        cameraController == null ||
        !cameraController!.value.isInitialized) {
      statusMessage.value = 'Camera not ready';
      Get.snackbar(
        'Error',
        'Camera is not ready. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isCapturing.value = true;
    countdown.value = 5;

    final coordinates = await getCurrentCoordinates();
    if (coordinates == null) {
      isCapturing.value = false;
      statusMessage.value = 'Location not available';
      Get.snackbar(
        'Error',
        'Location data is required for capture',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      await syncDeviceTime(); // Ensure NTP sync before capture
      while (countdown.value > 0) {
        await Future.delayed(const Duration(seconds: 1));
        countdown.value--;
      }
      _capturedTime = _capturedTime ?? DateTime.now().toUtc();
      final image = await cameraController!.takePicture();
      _capturedImage = image;
      print(
        'Photo captured at: ${_capturedTime?.toIso8601String()}, Location: $currentLocation',
      );
      Get.back(
        result: {
          'image': _capturedImage,
          'time': _capturedTime,
          'coordinates': currentLocation.value,
        },
      );
    } catch (e) {
      print('Error capturing photo: $e');
      statusMessage.value = 'Failed to capture photo';
      Get.snackbar(
        'Error',
        'Failed to capture photo. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCapturing.value = false;
    }
  }

  /// Perform check-in
  Future<void> performCheckIn({
    required Map<String, double>? coordinates,
    required String location,
    required String notes,
    required XFile image,
  }) async {
    if (coordinates == null) {
      statusMessage.value = 'Location not available';
      Get.snackbar(
        'Error',
        'Location data is required for check-in',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_capturedTime == null) {
      await syncDeviceTime();
      print(
        'Warning: _capturedTime was null, using synced time: ${_capturedTime?.toIso8601String()}',
      );
    }

    try {
      isLoading.value = true;
      statusMessage.value = '';
      print(
        'Sending check-in with coordinates: $coordinates, time: ${_capturedTime!.toIso8601String()}',
      );
      final response = await _service.checkIn(
        image,
        coordinates['latitude']!,
        coordinates['longitude']!,
        _capturedTime!.toIso8601String(),
      );
      statusMessage.value = response['message'] ?? 'Check-in successful';
      currentAttendance.value = response['attendance'] ?? {};

      // Store client-side time
      clientCheckInTime.value = _capturedTime;
      await saveClientTime('client_check_in_time', _capturedTime!);
      checkInTime.value = _formatTime(_capturedTime!.toIso8601String());
      print(
        'Using client-side check-in time: ${_capturedTime!.toIso8601String()}, formatted: ${checkInTime.value}',
      );

      if (currentAttendance['check_out'] != null) {
        checkOutTime.value = _formatTime(currentAttendance['check_out']);
        await saveClientTime(
          'client_check_out_time',
          DateTime.parse(currentAttendance['check_out']),
        );
        clientCheckOutTime.value = DateTime.parse(
          currentAttendance['check_out'],
        );
        _updateWorkingHours();
      }
      await fetchAttendanceHistory();
      Get.snackbar(
        'Success',
        'Check-in successful at ${checkInTime.value}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Check-in error: $e');
      statusMessage.value = 'Check-in failed';
      Get.snackbar(
        'Error',
        'Check-in failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  /// Perform check-out
  Future<void> performCheckOut({
    required Map<String, double>? coordinates,
    required String location,
    required String notes,
    required XFile image,
  }) async {
    if (coordinates == null) {
      statusMessage.value = 'Location not available';
      Get.snackbar(
        'Error',
        'Location data is required for check-out',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      statusMessage.value = '';
      await syncDeviceTime();
      print(
        'Sending check-out with coordinates: $coordinates, time: ${_capturedTime?.toIso8601String()}',
      );
      final response = await _service.checkOut(
        image,
        coordinates['latitude']!,
        coordinates['longitude']!,
        _capturedTime?.toIso8601String() ??
            DateTime.now().toUtc().toIso8601String(),
      );
      statusMessage.value = response['message'] ?? 'Check-out successful';
      currentAttendance.value = response['attendance'] ?? {};

      // Store client-side time
      clientCheckOutTime.value = _capturedTime;
      await saveClientTime('client_check_out_time', _capturedTime!);
      checkOutTime.value = _formatTime(_capturedTime!.toIso8601String());
      _updateWorkingHours();
      await fetchAttendanceHistory();
      Get.snackbar(
        'Success',
        'Check-out successful at ${checkOutTime.value}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Check-out error: $e');
      statusMessage.value = 'Check-out failed';
      Get.snackbar(
        'Error',
        'Check-out failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch attendance history
  Future<void> fetchAttendanceHistory() async {
    try {
      isLoading.value = true;
      final history = await _service.fetchAttendanceHistory();
      attendanceHistory.assignAll(history);
    } catch (e) {
      print('Fetch attendance history error: $e');
      statusMessage.value = 'Failed to load history';
      Get.snackbar(
        'Error',
        'Failed to load attendance history. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Format time
  String _formatTime(String? time) {
    if (time == null || time.isEmpty) {
      print('Time is null or empty, returning N/A');
      return 'N/A';
    }
    try {
      final dateTime = DateTime.parse(time).toLocal();
      String formattedTime = DateFormat('hh:mm a').format(dateTime);
      print('Formatted time: $formattedTime from input: $time');
      return formattedTime;
    } catch (e) {
      print('Time format error: $e for input: $time');
      return 'N/A';
    }
  }

  /// Calculate working hours
  void _updateWorkingHours() {
    if (currentAttendance['check_in'] != null &&
        currentAttendance['check_out'] != null) {
      try {
        final checkIn = DateTime.parse(currentAttendance['check_in']).toLocal();
        final checkOut = DateTime.parse(
          currentAttendance['check_out'],
        ).toLocal();
        final duration = checkOut.difference(checkIn);
        workingHours.value = '${duration.inHours}h ${duration.inMinutes % 60}m';
      } catch (e) {
        print('Working hours calculation error: $e');
        workingHours.value = 'N/A';
      }
    }
  }

  /// Get captured image
  XFile? getCapturedImageFile() => _capturedImage;

  /// Get captured time
  DateTime? getCapturedTime() => _capturedTime;

  /// Get captured coordinates
  Map<String, double> getCapturedCoordinates() => currentLocation.value;
}

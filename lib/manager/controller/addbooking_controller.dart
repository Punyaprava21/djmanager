import 'package:djmanager/manager/controller/booking_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/bookingservice/addbooking_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddBookingController extends GetxController {
  final AddBookingService _service = AddBookingService();
  final BookingController bookingController = Get.find<BookingController>();

  var vehicles = <Vehicle>[].obs;
  var selectedVehicle = Rxn<Vehicle>();
  var isLoadingVehicles = false.obs;
  var selectedDate = Rxn<DateTime>();
  var startTime = Rxn<TimeOfDay>();
  var endTime = Rxn<TimeOfDay>();
  var selectedShift = RxString("");

  @override
  void onInit() {
    super.onInit();
    fetchVehicles();
  }

  Future<void> fetchVehicles() async {
    try {
      isLoadingVehicles.value = true;
      vehicles.value = await _service.fetchVehicles();
      print("✅ Fetched ${vehicles.length} vehicles");
      if (vehicles.isEmpty) {
        Get.snackbar(
          "Warning",
          "No vehicles available",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      print("❌ Error fetching vehicles in controller: $e");
      Get.snackbar(
        "Error",
        "Failed to load vehicles: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoadingVehicles.value = false;
    }
  }

  Future<bool> addBooking({
    required int vehicleId,
    required String date,
    required String shift,
    required String name,
    String? email,
    required String contactNo,
    required String startingPlace,
    required String endingPlace,
    required String startTime,
    required String endTime,
    required String address,
    required double fullAmount,
    required double advanceAmount,
    required double pendingAmount,
    String? description,
    required String status,
    required String paymentStatus,
    required String paymentMethod,
  }) async {
    if (!['day', 'night'].contains(shift.toLowerCase())) {
      Get.snackbar(
        'Error',
        'Invalid shift value. Must be "day" or "night".',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
      );
      return false;
    }

    try {
      print(
        'Adding booking with params: vehicleId=$vehicleId, date=$date, shift=$shift',
      );
      final Booking? newBooking = await _service.addBooking(
        vehicleId: vehicleId,
        date: date,
        shift: shift,
        name: name,
        email: email,
        contactNo: contactNo,
        startingPlace: startingPlace,
        endingPlace: endingPlace,
        startTime: startTime,
        endTime: endTime,
        address: address,
        fullAmount: fullAmount,
        advanceAmount: advanceAmount,
        pendingAmount: pendingAmount,
        description: description,
        status: status,
        paymentStatus: paymentStatus,
        paymentMethod: paymentMethod,
      );

      if (newBooking != null) {
        print("✅ Booking added successfully: ID ${newBooking.id}");
        bookingController.addNewBooking(newBooking);
        Get.back();
        Get.snackbar(
          "Success",
          "Booking added successfully",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
          duration: const Duration(seconds: 2),
        );
        return true;
      } else {
        print("❌ No booking data returned from service");
        Get.snackbar(
          "Error",
          "No booking data returned from server. Please try again.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
          duration: const Duration(seconds: 3),
        );
        return false;
      }
    } catch (e) {
      print("❌ Error in AddBookingController: $e");
      Get.snackbar(
        "Error",
        "Failed to add booking: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        duration: const Duration(seconds: 3),
      );
      return false;
    }
  }
  bool validateTime() {
  if (startTime.value == null || endTime.value == null) return false;
  final startMinutes = startTime.value!.hour * 60 + startTime.value!.minute;
  final endMinutes = endTime.value!.hour * 60 + endTime.value!.minute;
  return endMinutes > startMinutes;
}

}

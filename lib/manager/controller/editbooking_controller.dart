import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/bookingservice/editbooking_service.dart';
import 'package:djmanager/manager/controller/booking_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class EditbookingController extends GetxController {
  final formKey = GlobalKey<FormState>();

  /// ---------- Customer fields ----------
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  /// ---------- Trip fields ----------
  final dateController = TextEditingController();
  final shiftController = TextEditingController();
  final startingPlaceController = TextEditingController();
  final endingPlaceController = TextEditingController();
  final startTimeController = TextEditingController();
  final endTimeController = TextEditingController();

  /// ---------- Payment fields ----------
  final fullAmountController = TextEditingController();
  final advanceAmountController = TextEditingController();
  final pendingAmountController = TextEditingController();
  final paymentStatusController = TextEditingController();

  /// ---------- Extra ----------
  final descriptionController = TextEditingController();
  final statusController = TextEditingController();

  var isSubmitting = false.obs;
  final EditbookingService _service = EditbookingService();

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    dateController.dispose();
    shiftController.dispose();
    startingPlaceController.dispose();
    endingPlaceController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
    fullAmountController.dispose();
    advanceAmountController.dispose();
    pendingAmountController.dispose();
    paymentStatusController.dispose();
    descriptionController.dispose();
    statusController.dispose();
    super.onClose();
  }

  /// Load booking data into controllers
  void loadBooking(Booking booking) {
    nameController.text = booking.name ?? '';
    emailController.text = booking.email ?? '';
    phoneController.text = booking.contactNo ?? '';
    addressController.text = booking.address ?? '';
    dateController.text = booking.date;
    shiftController.text = booking.shift;
    startingPlaceController.text = booking.startingPlace;
    endingPlaceController.text = booking.endingPlace;
    startTimeController.text = booking.startTime;
    endTimeController.text = booking.endTime;
    fullAmountController.text = booking.fullAmount.toString();
    advanceAmountController.text = booking.advanceAmount.toString();
    pendingAmountController.text = booking.pendingAmount.toString();
    paymentStatusController.text = booking.paymentStatus;
    descriptionController.text = booking.description ?? '';
    statusController.text = booking.status;
  }

  /// Submit updated booking
  ///
  ///
  ///
  ///
  ///
  String normalizeTime(String? time) {
  if (time == null || time.trim().isEmpty) {
    print('⚠️ normalizeTime: Empty or null time input, returning default');
    return '00:00:00';
  }
  try {
    time = time.trim();
    // Handle various time formats
    if (RegExp(r'^\d{1,2}:\d{2}:\d{2}$').hasMatch(time)) {
      // Already in HH:mm:ss format, ensure leading zeros
      final parts = time.split(':');
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}:${parts[2].padLeft(2, '0')}';
    } else if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(time)) {
      // HH:mm format, append seconds
      final parts = time.split(':');
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}:00';
    } else if (time.contains('AM') || time.contains('PM')) {
      // 12-hour format (e.g., "9:00 AM")
      final dt = DateFormat.jm().parse(time);
      return DateFormat('HH:mm:ss').format(dt);
    } else {
      // Try parsing as HH:mm
      final dt = DateFormat('HH:mm').parse(time);
      return DateFormat('HH:mm:ss').format(dt);
    }
  } catch (e) {
    print('⚠️ normalizeTime failed for "$time": $e');
    return '00:00:00'; // Fallback to valid default
  }
}

  Future<void> submitUpdate(Booking booking) async {
    if (!formKey.currentState!.validate()) return;

    isSubmitting.value = true;

    try {
      final bookingData = {
        'vehicle_id': booking.vehicleId,
        'date': dateController.text,
        'shift': shiftController.text,
        'starting_place': startingPlaceController.text,
        'ending_place': endingPlaceController.text,
        'start_time': normalizeTime(startTimeController.text),
        'end_time': normalizeTime(endTimeController.text),
        'full_amount': double.tryParse(fullAmountController.text) ?? 0.0,
        'advance_amount': double.tryParse(advanceAmountController.text) ?? 0.0,
        'pending_amount': double.tryParse(pendingAmountController.text) ?? 0.0,
        'description': descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
        'status': statusController.text,
        'payment_status': paymentStatusController.text,
        'created_by': booking.createdBy,
        'customer_id': booking.customerId,
        'customer_name': nameController.text,
        'customer_email': emailController.text,
        'customer_phone': phoneController.text,
        'customer_address': addressController.text,
      };

      print(
        '📤 Sending booking update data: $bookingData',
      ); // Log the exact data

      final updatedBooking = await _service.updateBooking(
        booking.id,
        bookingData,
      );

      if (updatedBooking != null) {
        final bookingController = Get.find<BookingController>();
        bookingController.updateBookingInList(updatedBooking);
      }

      Get.snackbar(
        'Success',
        'Booking updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
        colorText: Colors.black87,
      );

      Get.back(result: updatedBooking);
    } catch (e) {
      print('❌ Update error: $e'); // Log the raw error
      String errorMessage = e.toString();
      if (errorMessage.contains('start_time') ||
          errorMessage.contains('end_time')) {
        errorMessage =
            'Invalid time format. Please ensure start and end times are in HH:mm:ss format. Sent: start_time=${startTimeController.text}, end_time=${endTimeController.text}';
      }
      Get.snackbar(
        'Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.black87,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}

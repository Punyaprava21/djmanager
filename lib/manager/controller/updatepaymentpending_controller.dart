// import 'package:djmanager/manager/controller/booking_controller.dart';
// import 'package:djmanager/manager/models/booking_model.dart';
// import 'package:djmanager/manager/services/updatepaymentpending/updatepaymentpending_service.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';

// class UpdatePaymentController extends GetxController {
//   var selectedPaymentModes = <String, String>{}.obs;
//   var selectedBillType = 'Non-GST'.obs;
//   var subtotal = 0.0.obs;
//   var totalAmount = 0.0.obs;
//   var paymentBreakdown = 0.0.obs;
//   var balanceCredit = 0.0.obs;
//   var selectedItem = ''.obs;
//   var selectedDealer = ''.obs;
//   var invoiceNo = ''.obs;
//   var invoiceDate = DateTime.now().obs;
//   var isSaving = false.obs;
//   var booking = Rxn<Booking>(); // Reactive Booking
//   var _isUpdating = false;
//   var bookings = <Booking>[].obs;

//   @override
//   void onInit() {
//     super.onInit();
//     ever(selectedPaymentModes, (_) {
//       if (!_isUpdating) _calculateSummary();
//     });
//     ever(selectedBillType, (_) => _calculateSummary());
//   }

//   void setBooking(Booking? booking) {
//     if (booking == null) {
//       _showSnackbar('Error', 'Invalid booking data', Colors.redAccent);
//       return;
//     }
//     this.booking.value = booking;
//     print('setBooking: id=${booking.id}, name=${booking.name}, contactNo=${booking.contactNo}, address=${booking.address}');
//     subtotal.value = booking.fullAmount;
//     totalAmount.value = booking.fullAmount;
//     paymentBreakdown.value = booking.advanceAmount;
//     balanceCredit.value = booking.pendingAmount;
//     selectedItem.value = '${booking.vehicle?.type ?? 'N/A'} Booking';
//     selectedDealer.value = booking.name.isNotEmpty ? booking.name : 'Unknown';
//     selectedPaymentModes['Pending'] = balanceCredit.value.toStringAsFixed(2);
//     _calculateSummary();
//     update(); // Force UI rebuild
//   }

//   void togglePaymentMode(String mode) {
//     if (mode == 'Pending') return;
//     _isUpdating = true;
//     try {
//       if (selectedPaymentModes.containsKey(mode)) {
//         selectedPaymentModes.remove(mode);
//       } else {
//         selectedPaymentModes[mode] = '0';
//       }
//     } finally {
//       _isUpdating = false;
//       _calculateSummary();
//     }
//   }

//   void updateAmount(String mode, String value) {
//     if (mode == 'Pending') return;
//     _isUpdating = true;
//     try {
//       value = value.replaceAll(RegExp(r'[^\d.]'), '');
//       if (value.split('.').length > 2) return;
//       selectedPaymentModes[mode] = value;
//     } finally {
//       _isUpdating = false;
//       _calculateSummary();
//     }
//   }

//   void _calculateSummary() {
//     if (booking.value == null || _isUpdating) return;
//     _isUpdating = true;
//     try {
//       double currentPayments = paymentBreakdown.value;
//       for (var entry in selectedPaymentModes.entries) {
//         if (entry.key != 'Pending') {
//           currentPayments += double.tryParse(entry.value) ?? 0.0;
//         }
//       }
//       balanceCredit.value = totalAmount.value - currentPayments;
//       if (balanceCredit.value < 0) {
//         balanceCredit.value = 0;
//         for (var mode in selectedPaymentModes.keys.toList().reversed) {
//           if (mode != 'Pending') {
//             double currentAmount =
//                 double.tryParse(selectedPaymentModes[mode]!) ?? 0.0;
//             double maxAllowed =
//                 totalAmount.value - (currentPayments - currentAmount);
//             if (currentAmount > maxAllowed) {
//               selectedPaymentModes[mode] = maxAllowed > 0
//                   ? maxAllowed.toStringAsFixed(2)
//                   : '0';
//               _showSnackbar(
//                 'Warning',
//                 'Amount adjusted to prevent negative balance',
//                 Colors.orange,
//               );
//               break;
//             }
//           }
//         }
//       }
//       selectedPaymentModes['Pending'] = balanceCredit.value.toStringAsFixed(2);
//     } finally {
//       _isUpdating = false;
//     }
//   }

//   void toggleBillType(String type) {
//     selectedBillType.value = type;
//     if (type == 'GST' && booking.value != null) {
//       totalAmount.value = booking.value!.fullAmount * 1.18;
//     } else {
//       totalAmount.value = booking.value?.fullAmount ?? 0.0;
//     }
//     _calculateSummary();
//   }

//   Future<void> savePayment() async {
//     if (selectedPaymentModes.length <= 1) {
//       _showSnackbar(
//         'Error',
//         'Please select at least one payment mode',
//         Colors.redAccent,
//       );
//       return;
//     }

//     double totalNewPayment = 0.0;
//     List<Map<String, dynamic>> payments = [];
//     for (var entry in selectedPaymentModes.entries) {
//       if (entry.key != 'Pending') {
//         final newPayment = double.tryParse(entry.value) ?? 0.0;
//         if (newPayment <= 0) {
//           _showSnackbar(
//             'Error',
//             'All payment amounts must be greater than 0',
//             Colors.redAccent,
//           );
//           return;
//         }
//         totalNewPayment += newPayment;
//         payments.add({
//           'amount': newPayment,
//           'payment_method': entry.key.toLowerCase(),
//           'note':
//               'Payment via ${entry.key} received on ${DateTime.now().toIso8601String()}',
//         });
//       }
//     }

//     final confirmed = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: Colors.grey[900],
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Text(
//           'Confirm Payment',
//           style: GoogleFonts.poppins(
//             color: Colors.white,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         content: Text(
//           'Add ₹${totalNewPayment.toStringAsFixed(2)} via ${selectedPaymentModes.keys.where((k) => k != 'Pending').join(", ")}?\n\nNew Balance: ₹${balanceCredit.value.toStringAsFixed(2)}',
//           style: GoogleFonts.poppins(color: Colors.grey[300]),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(result: false),
//             child: Text(
//               'Cancel',
//               style: GoogleFonts.poppins(color: Colors.grey),
//             ),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//             onPressed: () => Get.back(result: true),
//             child: Text(
//               'Confirm',
//               style: GoogleFonts.poppins(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirmed != true) return;

//     isSaving.value = true;
//     try {
//       final mainController = Get.find<BookingController>();
//       final updatePaymentService = UpdatePaymentService();

//       Map<String, dynamic>? lastResponse;
//       for (var payment in payments) {
//         lastResponse = await updatePaymentService.updatePayment(
//           bookingId: booking.value!.id.toInt(), // Convert to int if needed
//           data: payment,
//         );
//       }

//       if (lastResponse != null) {
//         final bookingData = lastResponse['data']['booking'];
//         print('API Response Booking Data: $bookingData');
//         final updatedBooking = Booking.fromJson(bookingData);

//         if (mainController.bookings.isNotEmpty) {
//           mainController.updateBookingInList(updatedBooking);
//         } else {
//           print('Warning: Booking list is empty in mainController');
//         }
//         setBooking(updatedBooking);
//         _calculateSummary();

//         _showSnackbar(
//           'Success',
//           'Payment updated! New balance: ₹${updatedBooking.pendingAmount.toStringAsFixed(2)}',
//           Colors.green,
//         );

//         await Future.delayed(const Duration(seconds: 3));
//         Get.back(result: updatedBooking);
//       } else {
//         throw Exception('No response received from the API');
//       }
//     } catch (e) {
//       _showSnackbar('Error', 'Failed to update payment: $e', Colors.redAccent);
//     } finally {
//       isSaving.value = false;
//     }
//   }

//   Future<void> updateBookingInList(Booking updatedBooking) async {
//     int index = bookings.indexWhere(
//       (booking) => booking.id == updatedBooking.id,
//     );
//     if (index != -1) {
//       bookings[index] = updatedBooking;
//       update();
//     } else {
//       print('Booking with id ${updatedBooking.id} not found in the list');
//     }
//   }

//   void _showSnackbar(String title, String message, Color color) {
//     Get.snackbar(
//       title,
//       message,
//       backgroundColor: color,
//       colorText: Colors.white,
//       snackPosition: SnackPosition.TOP,
//       duration: const Duration(seconds: 3),
//       margin: const EdgeInsets.all(16),
//       borderRadius: 8,
//     );
//   }
// }

import 'package:djmanager/manager/controller/booking_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/updatepaymentpending/updatepaymentpending_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class UpdatePaymentController extends GetxController {
  var selectedPaymentModes = <String, String>{}.obs;
  var selectedBillType = 'Non-GST'.obs;
  var subtotal = 0.0.obs;
  var totalAmount = 0.0.obs;
  var paymentBreakdown = 0.0.obs;
  var balanceCredit = 0.0.obs;
  var selectedItem = ''.obs;
  var selectedDealer = ''.obs;
  var invoiceNo = ''.obs;
  var invoiceDate = DateTime.now().obs;
  var isSaving = false.obs;
  var booking = Rxn<Booking>();
  var _isUpdating = false;
  var bookings = <Booking>[].obs;

  @override
  void onInit() {
    super.onInit();
    ever(selectedPaymentModes, (_) {
      if (!_isUpdating) _calculateSummary();
    });
    ever(selectedBillType, (_) => _calculateSummary());
  }

  void setBooking(Booking? booking) {
    if (booking == null) {
      _showSnackbar('Error', 'Invalid booking data', Colors.redAccent);
      return;
    }
    this.booking.value = booking;
    print(
      'setBooking: id=${booking.id}, name=${booking.name}, contactNo=${booking.contactNo}, address=${booking.address}',
    );
    subtotal.value = booking.fullAmount;
    totalAmount.value = booking.fullAmount;
    paymentBreakdown.value = booking.advanceAmount;
    balanceCredit.value = booking.pendingAmount;
    selectedItem.value = '${booking.vehicle?.type ?? 'N/A'} Booking';
    selectedDealer.value = booking.name.isNotEmpty ? booking.name : 'Unknown';
    selectedPaymentModes['Pending'] = balanceCredit.value.toStringAsFixed(2);
    _calculateSummary();
    update();
  }

  void togglePaymentMode(String mode) {
    if (mode == 'Pending') return;
    _isUpdating = true;
    try {
      if (selectedPaymentModes.containsKey(mode)) {
        selectedPaymentModes.remove(mode);
      } else {
        selectedPaymentModes[mode] = '0';
      }
    } finally {
      _isUpdating = false;
      _calculateSummary();
    }
  }

  void updateAmount(String mode, String value) {
    if (mode == 'Pending') return;
    _isUpdating = true;
    try {
      value = value.replaceAll(RegExp(r'[^\d.]'), '');
      if (value.split('.').length > 2) return;
      selectedPaymentModes[mode] = value;
    } finally {
      _isUpdating = false;
      _calculateSummary();
    }
  }

  void _calculateSummary() {
    if (booking.value == null || _isUpdating) return;
    _isUpdating = true;
    try {
      double currentPayments = paymentBreakdown.value;
      for (var entry in selectedPaymentModes.entries) {
        if (entry.key != 'Pending') {
          currentPayments += double.tryParse(entry.value) ?? 0.0;
        }
      }
      balanceCredit.value = totalAmount.value - currentPayments;
      if (balanceCredit.value < 0) {
        balanceCredit.value = 0;
        for (var mode in selectedPaymentModes.keys.toList().reversed) {
          if (mode != 'Pending') {
            double currentAmount =
                double.tryParse(selectedPaymentModes[mode]!) ?? 0.0;
            double maxAllowed =
                totalAmount.value - (currentPayments - currentAmount);
            if (currentAmount > maxAllowed) {
              selectedPaymentModes[mode] = maxAllowed > 0
                  ? maxAllowed.toStringAsFixed(2)
                  : '0';
              _showSnackbar(
                'Warning',
                'Amount adjusted to prevent negative balance',
                Colors.orange,
              );
              break;
            }
          }
        }
      }
      selectedPaymentModes['Pending'] = balanceCredit.value.toStringAsFixed(2);
    } finally {
      _isUpdating = false;
    }
  }

  void toggleBillType(String type) {
    selectedBillType.value = type;
    if (type == 'GST' && booking.value != null) {
      totalAmount.value = booking.value!.fullAmount * 1.18;
    } else {
      totalAmount.value = booking.value?.fullAmount ?? 0.0;
    }
    _calculateSummary();
  }

  // Helper function to map payment mode to API expected values
  String getApiPaymentMethod(String mode) {
    switch (mode) {
      case 'Cash':
        return 'cash';
      case 'Card':
        return 'card';
      case 'Bank Transfer':
        return 'bank_transfer';
      case 'UPI':
        return 'upi';
      default:
        return mode.toLowerCase();
    }
  }

  Future<void> savePayment() async {
    if (selectedPaymentModes.length <= 1) {
      _showSnackbar(
        'Error',
        'Please select at least one payment mode',
        Colors.redAccent,
      );
      return;
    }

    double totalNewPayment = 0.0;

    List<Map<String, dynamic>> payments = [];
    for (var entry in selectedPaymentModes.entries) {
      if (entry.key != 'Pending') {
        final newPayment = double.tryParse(entry.value) ?? 0.0;
        if (newPayment <= 0) return; // keep validation

        Map<String, dynamic> paymentData = {
          'amount': newPayment,
          'payment_method': getApiPaymentMethod(entry.key),
          'note':
              'Payment via ${entry.key} received on ${DateTime.now().toIso8601String()}',
        };

        // Add transaction number and status for non-cash payments
        if (entry.key != 'Cash') {
          paymentData['transaction_no'] =
              'TXN-${DateTime.now().millisecondsSinceEpoch}';
          paymentData['status'] = 'completed';
        }

        payments.add(paymentData);
        totalNewPayment += newPayment;
      }
    }

    // Confirm dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Confirm Payment',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Add ₹${totalNewPayment.toStringAsFixed(2)} via ${selectedPaymentModes.keys.where((k) => k != 'Pending').join(", ")}?\n\nNew Balance: ₹${balanceCredit.value.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(color: Colors.grey[300]),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Get.back(result: true),
            child: Text(
              'Confirm',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    isSaving.value = true;
    try {
      final mainController = Get.find<BookingController>();
      final updatePaymentService = UpdatePaymentService();

      Map<String, dynamic>? lastResponse;
      for (var payment in payments) {
        lastResponse = await updatePaymentService.updatePayment(
          bookingId: booking.value!.id,
          data: payment,
        );
      }

      if (lastResponse != null) {
        final bookingData = lastResponse['data']['booking'];
        print('API Response Booking Data: $bookingData');

        // Preserve original customer details
        final originalBooking = booking.value!;
        final updatedBooking = Booking.fromJson(bookingData).copyWith(
          name: originalBooking.name,
          contactNo: originalBooking.contactNo,
          address: originalBooking.address,
          customer: originalBooking.customer,
          email: originalBooking.email,
        );

        if (mainController.bookings.isNotEmpty) {
          mainController.updateBookingInList(updatedBooking);
        } else {
          print('Warning: Booking list is empty in mainController');
        }
        setBooking(updatedBooking);
        _calculateSummary();

        _showSnackbar(
          'Success',
          'Payment updated! New balance: ₹${updatedBooking.pendingAmount.toStringAsFixed(2)}',
          Colors.green,
        );

        await Future.delayed(const Duration(seconds: 3));
        Get.back(result: updatedBooking);
      } else {
        throw Exception('No response received from the API');
      }
    } catch (e) {
      _showSnackbar('Error', 'Failed to update payment: $e', Colors.redAccent);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> updateBookingInList(Booking updatedBooking) async {
    int index = bookings.indexWhere(
      (booking) => booking.id == updatedBooking.id,
    );
    if (index != -1) {
      bookings[index] = updatedBooking;
      update();
    } else {
      print('Booking with id ${updatedBooking.id} not found in the list');
    }
  }

  void _showSnackbar(String title, String message, Color color) {
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }
}

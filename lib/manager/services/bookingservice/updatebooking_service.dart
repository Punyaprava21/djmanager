import 'dart:convert';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class UpdateBookingService {
  /// Updates the advance_amount for a specific booking via PATCH request.
  /// Returns the updated Booking on success, or null on failure.
  static Future<Booking?> updateBooking(int bookingId, double advanceAmount) async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings/$bookingId");
      final body = jsonEncode({
        "advance_amount": advanceAmount.toStringAsFixed(2), // Send as string (e.g., "300.00")
        // Remove pending_amount and payment_status if not required by API
        // "pending_amount": (fullAmount - advanceAmount).toStringAsFixed(2),
        // "payment_status": advanceAmount >= fullAmount ? "paid" : "partial",
      });
      print("📡 PATCH $url with body: $body");

      final response = await http.patch( // Try PATCH first; switch to PUT if needed
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );

      print("📥 Response [${response.statusCode}]: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final Map<String, dynamic> bookingJson = data['data'];
          final updatedBooking = Booking.fromJson(bookingJson);
          print("✅ Booking updated successfully: ID ${updatedBooking.id}");
          return updatedBooking;
        } else {
          throw Exception(data['message'] ?? 'Failed to update booking');
        }
      } else if (response.statusCode == 422) {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        throw Exception(
          "Validation error: ${errorData['message'] ?? 'Invalid data'} - ${errorData['errors']?.toString() ?? ''}",
        );
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        throw Exception(
          "Failed to update booking. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("❌ Error updating booking: $e");
      throw Exception("Error updating booking: $e");
    }
  }
}
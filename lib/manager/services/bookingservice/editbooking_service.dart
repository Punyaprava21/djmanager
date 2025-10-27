import 'dart:convert';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class EditbookingService {
  ///
  /// [bookingId] The ID of the booking to update
  /// [bookingData] A map containing the updated booking fields
  Future<Booking> updateBooking(
    int bookingId,
    Map<String, dynamic> bookingData,
  ) async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings/$bookingId");
      print("📡 PUT $url");
      print("📤 Request body: ${jsonEncode(bookingData)}");

      final response = await http.put(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(bookingData),
      );

      print("📥 Response [${response.statusCode}]: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Booking.fromJson(data['data'] as Map<String, dynamic>);
        } else {
          final message = data['message'] ?? 'Failed to update booking';
          throw Exception(message);
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else if (response.statusCode == 422) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final errors = data['errors'] ?? {};
        String errorMessage = "Validation failed: ${errors.toString()}";
        if (errors.containsKey('start_time') ||
            errors.containsKey('end_time')) {
          errorMessage =
              "Invalid time format for ${errors.containsKey('start_time') ? 'start_time' : ''}${errors.containsKey('start_time') && errors.containsKey('end_time') ? ' and ' : ''}${errors.containsKey('end_time') ? 'end_time' : ''}. Expected format: HH:mm:ss. Sent: start_time=${bookingData['start_time'] ?? 'null'}, end_time=${bookingData['end_time'] ?? 'null'}";
        } else if (errors.containsKey('startTime') ||
            errors.containsKey('endTime')) {
          errorMessage =
              "Field name mismatch. Server may expect 'startTime' and 'endTime'. Sent: start_time=${bookingData['start_time'] ?? 'null'}, end_time=${bookingData['end_time'] ?? 'null'}";
        } else {
          errorMessage =
              "Validation failed: ${errors.toString()}. Sent: start_time=${bookingData['start_time'] ?? 'null'}, end_time=${bookingData['end_time'] ?? 'null'}";
        }
        throw Exception(errorMessage);
      } else {
        throw Exception(
          "Failed to update booking. Status code: ${response.statusCode}, Body: ${response.body}",
        );
      }
    } catch (e) {
      print("❌ Error updating booking: $e");
      throw Exception("Error updating booking: $e");
    }
  }
}

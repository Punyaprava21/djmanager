import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';

class DeleteBookingService {
  /// Deletes a booking by its ID
  /// [bookingId] The ID of the booking to delete
  Future<void> deleteBooking(int bookingId) async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authorization token is missing');
      }

      final url = Uri.parse('$baseUrl/bookings/$bookingId');
      print('📡 DELETE $url');

      final response = await http.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response [${response.statusCode}]: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        if (data == null || data['success'] == true) {
          return; // Success, no further action needed
        } else {
          final message = data?['message'] ?? 'Failed to delete booking';
          throw Exception(message);
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid token or session expired');
      } else if (response.statusCode == 404) {
        throw Exception('Booking not found');
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        final message = data?['message'] ?? 'Failed to delete booking';
        throw Exception('Failed to delete booking: $message (Status: ${response.statusCode})');
      }
    } catch (e) {
      print('❌ Error deleting booking: $e');
      throw Exception('Error deleting booking: $e');
    }
  }
}
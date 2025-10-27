import 'dart:convert';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class UpdatePaymentService {
  // Base URL for the API
 

  /// Updates the payment for a specific booking.
  /// 
  /// Parameters:
  /// - [bookingId]: The ID of the booking to update the payment for.
  /// - [data]: The payment data (e.g., {"amount": 40, "payment_method": "cash", "note": "Received in office"}).
  /// - [token]: Optional authentication token. If not provided, it will be fetched from TokenHelper.
  /// 
  /// Returns:
  /// - A [Map<String, dynamic>] containing the API response data.
  /// 
  /// Throws:
  /// - [Exception] if the token is unavailable or the API request fails.
  Future<Map<String, dynamic>> updatePayment({
    required int bookingId,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    try {
      // Fetch token if not provided
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not available. Please login again.');
      }

      // Construct the API URL with the dynamic booking ID
      final url = Uri.parse('$baseUrl/manager/bookings/$bookingId/update-payment');

      // Make the POST request
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      // Log the request for debugging
      print('📡 POST $url: ${jsonEncode(data)}');
      print('📥 Response [${response.statusCode}]: ${response.body}');

      // Parse the response
      final responseData = jsonDecode(response.body);

      // Check if the request was successful
      if (response.statusCode == 200 && responseData['success'] == true) {
        return responseData; // Return the full response data
      } else {
        // Handle error response
        throw Exception(
          responseData['message'] ??
              'Failed to update payment: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      // Log and rethrow the error
      print('❌ Error updating payment: $e');
      throw Exception('Error updating payment: $e');
    }
  }
}
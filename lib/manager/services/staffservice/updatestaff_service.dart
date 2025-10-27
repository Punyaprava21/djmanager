import 'dart:convert';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class UpdatestaffService {
  Future<Map<String, dynamic>> updateStaff({
    required int id,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/employees/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      print('📡 PUT $baseUrl/employees/$id: ${jsonEncode(data)}');
      print('📥 Response [${response.statusCode}]: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Return the response data directly, as it contains the updated staff details
        return responseData;
      } else {
        // Handle non-200 status codes with specific error messages
        throw Exception(
          responseData['message'] ??
              'Failed to update staff: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Error updating staff: $e');
      throw Exception('Error updating staff: $e');
    }
  }

  Future<void> deleteStaff({required int id, String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/employees/$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 DELETE $baseUrl/employees/$id');
      print('📥 Response [${response.statusCode}]: ${response.body}');

      if (response.statusCode != 200) {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ??
              'Failed to delete staff: HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Error deleting staff: $e');
      throw Exception('Error deleting staff: $e');
    }
  }
}
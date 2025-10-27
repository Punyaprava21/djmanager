import 'dart:convert';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class StaffService {
  Future<Map<String, dynamic>> getStaffSummary({String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        print("❌ Token missing. User must login again.");
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/employees/manager-summary'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print("👥 Staff summary response: $data");

      if (response.statusCode == 200) {
        return data as Map<String, dynamic>;
      } else {
        final message = data['message'] ?? 'Failed to fetch staff summary';
        print("❌ API error: $message");
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching staff summary: $e");
      throw Exception('Error fetching staff summary: $e');
    }
  }

  Future getStaffById(int id) async {}
}

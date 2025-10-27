import 'dart:convert';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class ChangepasswordService {
  /// Change user password
  Future<void> changePassword({
    String? token,
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      // ✅ Fetch token from TokenHelper if not provided
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        print("❌ Token missing. User must login again.");
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/user/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        }),
      );

      final data = jsonDecode(response.body);
      print("📝 Change password response: $data");

      if (response.statusCode == 200) {
        // ✅ Save new token if returned
        if (data['access_token'] != null &&
            data['access_token'].toString().isNotEmpty) {
          await TokenHelper.saveToken(data['access_token']);
          print("🔑 New token saved after password change.");
        }
      } else {
        // Show exact API error in debug
        final message = data['message'] ?? 'Failed to change password';
        print("❌ Change password failed: $message");
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error changing password: $e");
      throw Exception('Error changing password: $e');
    }
  }
}

import 'dart:convert';
import 'dart:async';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class LoginService {
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String token = data['access_token'] ?? '';
        final Map<String, dynamic> user = data['user'] ?? {};

        if (token.isEmpty || user.isEmpty) {
          throw Exception('Invalid response from server');
        }

        // Save token & user once
        await TokenHelper.saveToken(token);
        await TokenHelper.saveUser(user);

        return {'token': token, 'user': user};
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Login failed');
      }
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }
}

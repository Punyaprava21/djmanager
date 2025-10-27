import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TokenHelper {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'user_data';

  // Save token
  static Future<void> saveToken(String token) async {
    if (token.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    print("🔑 Token saved: $token");
  }

  // Get token
  
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }


  // Save user data
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
    print("👤 User saved: ${user['name'] ?? user.toString()}");
  }


  // Get user data
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString == null) return null;
    return Map<String, dynamic>.from(jsonDecode(userString));
  }

}

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';

class DashboardService {
  Future<Map<String, dynamic>> fetchDashboard({String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/dashboard'), // https://test.dailyodianews.in/api/dashboard
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Offload JSON parsing to a background isolate
      final data = await compute(jsonDecode, response.body) as Map<String, dynamic>;
      print("📝 Fetch dashboard response: $data");

      if (response.statusCode == 200) {
        return data;
      } else {
        final message = data['message'] ?? 'Failed to fetch dashboard data';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching dashboard data: $e");
      throw Exception('Error fetching dashboard data: $e');
    }
  }
}
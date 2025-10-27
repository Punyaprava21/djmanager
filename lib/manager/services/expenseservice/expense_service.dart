import 'dart:convert';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class ExpenseService {
  /// Fetch all expenses
  Future<List<Map<String, dynamic>>> fetchAllExpenses({String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/expenses/all'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print("📝 Fetch expenses response: $data");

      if (response.statusCode == 200) {
        // ✅ Use correct key 'expenses'
        if (data['expenses'] != null && data['expenses'] is List) {
          return List<Map<String, dynamic>>.from(data['expenses']);
        } else {
          print("⚠️ Unexpected data format, returning empty list");
          return [];
        }
      } else {
        final message = data['message'] ?? 'Failed to fetch expenses';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching expenses: $e");
      throw Exception('Error fetching expenses: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchMonthexpense({String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/expenses/all?date_filter=this_month'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print("📝 Fetch expenses response: $data");

      if (response.statusCode == 200) {
        // ✅ Use correct key 'expenses'
        if (data['expenses'] != null && data['expenses'] is List) {
          return List<Map<String, dynamic>>.from(data['expenses']);
        } else {
          print("⚠️ Unexpected data format, returning empty list");
          return [];
        }
      } else {
        final message = data['message'] ?? 'Failed to fetch expenses';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching expenses: $e");
      throw Exception('Error fetching expenses: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchTodayexpense({String? token}) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/expenses/all?date_filter=today'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print("📝 Fetch expenses response: $data");

      if (response.statusCode == 200) {
        // ✅ Use correct key 'expenses'
        if (data['expenses'] != null && data['expenses'] is List) {
          return List<Map<String, dynamic>>.from(data['expenses']);
        } else {
          print("⚠️ Unexpected data format, returning empty list");
          return [];
        }
      } else {
        final message = data['message'] ?? 'Failed to fetch expenses';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching expenses: $e");
      throw Exception('Error fetching expenses: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDateexpense({
    String? token,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      token ??= await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not available. Please login again.');
      }

      // Format dates as yyyy-MM-dd
      final start = startDate.toIso8601String().split('T')[0];
      final end = endDate.toIso8601String().split('T')[0];

      final response = await http.get(
        Uri.parse(
          '$baseUrl/expenses/all?date_filter=custom&start_date=$start&end_date=$end',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      print("📝 Fetch expenses response: $data");

      if (response.statusCode == 200) {
        if (data['expenses'] != null && data['expenses'] is List) {
          return List<Map<String, dynamic>>.from(data['expenses']);
        } else {
          print("⚠️ Unexpected data format, returning empty list");
          return [];
        }
      } else {
        final message = data['message'] ?? 'Failed to fetch expenses';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching expenses: $e");
      throw Exception('Error fetching expenses: $e');
    }
  }
}

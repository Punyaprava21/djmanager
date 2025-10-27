import 'dart:convert';
import 'package:djmanager/manager/models/recentactivities_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class Employeerecentactivities {
  static const Duration _timeoutDuration = Duration(seconds: 30);

  Future<List<Activity>> fetchEmployeerecentactivities() async {
    final token = await TokenHelper.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authorization token is missing");
    }

    // Ensure no duplicate 'api' by checking baseUrl
    final url = Uri.parse(
      '$baseUrl/activities/latest',
    ); // Adjusted to avoid duplication
    print("📡 GET $url");

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeoutDuration);

      print("📥 Response [${response.statusCode}]: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          return (data['data'] as List)
              .map((json) => Activity.fromJson(json))
              .toList();
        } else {
          throw Exception(data['message'] ?? 'No activities found');
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          throw Exception(
            errorData['message'] ??
                'Failed to fetch activities. Status code: ${response.statusCode}',
          );
        } catch (_) {
          throw Exception(
            'Failed to fetch activities. Status code: ${response.statusCode}',
          );
        }
      }
    } catch (e) {
      print('Fetch activities error: $e');
      throw Exception('Failed to fetch activities: $e');
    }
  }
}

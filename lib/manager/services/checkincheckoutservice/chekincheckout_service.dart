import 'dart:convert';
import 'dart:io';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ChekincheckoutService {
  static const Duration _timeoutDuration = Duration(seconds: 30);

  /// Check internet connectivity
  Future<bool> _isConnected() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (e) {
      print('Error checking connectivity: $e');
      return false;
    }
  }

  /// Validate photo file
  Future<bool> _validatePhoto(XFile photo) async {
    try {
      final file = File(photo.path);
      return await file.exists() && await file.length() > 0;
    } catch (e) {
      print('Error validating photo: $e');
      return false;
    }
  }

  /// Perform check-in
  Future<Map<String, dynamic>> checkIn(
    XFile photo,
    double latitude,
    double longitude,
    String? capturedTime,
  ) async {
    if (!await _isConnected()) {
      throw Exception('No internet connection');
    }
    if (!await _validatePhoto(photo)) {
      throw Exception('Invalid or inaccessible photo file');
    }

    String? token;
    try {
      token = await TokenHelper.getToken();
    } catch (e) {
      print('Error fetching token: $e');
      throw Exception('Failed to retrieve authorization token: $e');
    }

    if (token == null || token.isEmpty) {
      throw Exception('Authorization token is missing');
    }

    final url = Uri.parse('$baseUrl/employees/check-in');
    print('📡 POST $url');

    var request = http.MultipartRequest('POST', url)
      ..headers['Accept'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(await http.MultipartFile.fromPath('photo', photo.path))
      ..fields['latitude'] = latitude.toString()
      ..fields['longitude'] = longitude.toString()
      ..fields['captured_time'] =
          capturedTime ?? DateTime.now().toUtc().toIso8601String();

    try {
      final response = await request.send().timeout(_timeoutDuration);
      final responseBody = await response.stream.bytesToString();

      print('📥 Response [${response.statusCode}]: $responseBody');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = jsonDecode(responseBody);
          if (data.containsKey('message') &&
              data['message'].toString().toLowerCase().contains('success')) {
            print('Check-in successful');
            return data;
          } else {
            throw Exception(data['message'] ?? 'Check-in failed');
          }
        } catch (e) {
          throw Exception('Invalid response format: $e');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid token or session expired');
      } else {
        throw Exception(
          'Failed to check-in. Status code: ${response.statusCode}, Body: $responseBody',
        );
      }
    } catch (e) {
      print('Check-in error: $e');
      throw Exception('Check-in failed: $e');
    }
  }

  /// Perform check-out
  Future<Map<String, dynamic>> checkOut(
    XFile photo,
    double latitude,
    double longitude,
    String? capturedTime,
  ) async {
    if (!await _isConnected()) {
      throw Exception('No internet connection');
    }
    if (!await _validatePhoto(photo)) {
      throw Exception('Invalid or inaccessible photo file');
    }

    String? token;
    try {
      token = await TokenHelper.getToken();
    } catch (e) {
      print('Error fetching token: $e');
      throw Exception('Failed to retrieve authorization token: $e');
    }

    if (token == null || token.isEmpty) {
      throw Exception('Authorization token is missing');
    }

    final url = Uri.parse('$baseUrl/employees/check-out');
    print('📡 POST $url');

    var request = http.MultipartRequest('POST', url)
      ..headers['Accept'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(await http.MultipartFile.fromPath('photo', photo.path))
      ..fields['latitude'] = latitude.toString()
      ..fields['longitude'] = longitude.toString()
      ..fields['captured_time'] =
          capturedTime ?? DateTime.now().toUtc().toIso8601String();

    try {
      final response = await request.send().timeout(_timeoutDuration);
      final responseBody = await response.stream.bytesToString();

      print('📥 Response [${response.statusCode}]: $responseBody');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data = jsonDecode(responseBody);
          if (data.containsKey('message') &&
              data['message'].toString().toLowerCase().contains('success')) {
            print('Check-out successful');
            return data;
          } else {
            throw Exception(data['message'] ?? 'Check-out failed');
          }
        } catch (e) {
          throw Exception('Invalid response format: $e');
        }
      } else {
        throw Exception(
          'Failed to check-out. Status code: ${response.statusCode}, Body: $responseBody',
        );
      }
    } catch (e) {
      print('Check-out error: $e');
      throw Exception('Check-out failed: $e');
    }
  }

  /// Fetch attendance history
  Future<List<Map<String, dynamic>>> fetchAttendanceHistory() async {
    if (!await _isConnected()) {
      throw Exception('No internet connection');
    }

    String? token;
    try {
      token = await TokenHelper.getToken();
    } catch (e) {
      print('Error fetching token: $e');
      throw Exception('Failed to retrieve authorization token: $e');
    }

    if (token == null || token.isEmpty) {
      throw Exception('Authorization token is missing');
    }

    final url = Uri.parse('$baseUrl/employees/attendance-history');
    print('📡 GET $url');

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

      print('📥 Raw Response [${response.statusCode}]: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final List<dynamic> data = jsonDecode(response.body);
          final history = data
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
          print('Parsed attendance history: $history');
          return history;
        } catch (e) {
          throw Exception('Invalid response format: $e');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid token or session expired');
      } else {
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          throw Exception(
            errorData['message'] ??
                'Failed to fetch attendance history. Status code: ${response.statusCode}',
          );
        } catch (_) {
          throw Exception(
            'Failed to fetch attendance history. Status code: ${response.statusCode}, Body: ${response.body}',
          );
        }
      }
    } catch (e) {
      print('Fetch attendance history error: $e');
      throw Exception('Failed to fetch attendance history: $e');
    }
  }
}

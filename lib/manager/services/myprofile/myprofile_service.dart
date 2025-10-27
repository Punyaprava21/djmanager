import 'dart:io';
import 'dart:convert';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class MyprofileService {
  /// Helper to create MultipartFile in a separate isolate

  Future<http.MultipartFile> _createMultipartFile(
    String field,
    String path,
  ) async {
    return compute((data) async {
      return await http.MultipartFile.fromPath(field, data);
    }, path);
  }

  /// Fetch user profile
  Future<Map<String, dynamic>?> getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('Get profile response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        final body = response.body;
        if (body.startsWith('<!DOCTYPE html>')) {
          throw Exception(
            'Server returned HTML. Status: ${response.statusCode}',
          );
        }
        try {
          final errorData = jsonDecode(body);
          throw Exception(
            errorData['message'] ?? 'Failed to fetch user profile',
          );
        } catch (_) {
          throw Exception(
            'Failed to fetch user profile. Status: ${response.statusCode}',
          );
        }
      }
    } catch (e) {
      print('Get profile error: $e');
      throw Exception('Error fetching profile: $e');
    }
  }
  
  





  /// Update profile with optional profile photo
  /// Update profile with optional profile photo
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String email,
    required String phone,
    File? profilePhoto,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/user/profile');
      var request = http.MultipartRequest('POST', uri);

      // Add form fields
      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['phone_no'] = phone;

      // Add profile photo if exists
      if (profilePhoto != null && await profilePhoto.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('profile_photo', profilePhoto.path),
        );
        print('✅ Added profile photo: ${profilePhoto.path}');
      }

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Send request
      final streamedResponse = await request.send();
      final responseString = await streamedResponse.stream.bytesToString();
      print(
        'Update profile response: ${streamedResponse.statusCode} $responseString',
      );

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        try {
          return jsonDecode(responseString) as Map<String, dynamic>;
        } catch (e) {
          throw Exception('Failed to parse response: $e');
        }
      } else {
        if (responseString.startsWith('<!DOCTYPE html>')) {
          throw Exception(
            'Server returned HTML. Status: ${streamedResponse.statusCode}',
          );
        }
        try {
          final errorData = jsonDecode(responseString);
          throw Exception(errorData['message'] ?? 'Failed to update profile');
        } catch (_) {
          throw Exception(
            'Failed to update profile. Status: ${streamedResponse.statusCode}',
          );
        }
      }
    } catch (e) {
      print('Update profile error: $e');
      throw Exception('Error updating profile: $e');
    }
  }
}

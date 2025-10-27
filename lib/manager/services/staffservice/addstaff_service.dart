import 'dart:io';
import 'dart:convert';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class AddstaffService {
  Future<Map<String, dynamic>> addStaff({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNo,
    required String dob,
    required String gender,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String idProofType,
    required String idProofNo,
    required String designation,
    required double salary,
    File? profilePhoto, // optional
    String? token,
  }) async {
    token ??= await TokenHelper.getToken();

    if (token == null || token.isEmpty) {
      throw Exception("Token not found. Please login again.");
    }

    final uri = Uri.parse('$baseUrl/employees');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    // Add text fields
    request.fields.addAll({
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'phone_no': phoneNo,
      'dob': dob,
      'gender': gender,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'id_proof_type': idProofType,
      'id_proof_no': idProofNo,
      'designation': designation,
      'salary': salary.toString(),
    });

    // Add profile photo if exists
    if (profilePhoto != null && await profilePhoto.exists()) {
      final fileName = basename(profilePhoto.path);
      request.files.add(
        await http.MultipartFile.fromPath(
          'profile_photo',
          profilePhoto.path,
          filename: fileName,
        ),
      );
    }

    // Send request
    final response = await request.send();
    final respStr = await response.stream.bytesToString();

    try {
      final decoded = json.decode(respStr);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'data': decoded};
      } else {
        return {
          'success': false,
          'message': decoded['message'] ?? 'Failed to add staff',
        };
      }
    } catch (e) {
      throw Exception('Failed to parse response: $respStr');
    }
  }
}

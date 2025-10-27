import 'dart:convert';
import 'package:djmanager/manager/models/employeeuser_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:djmanager/manager/utility/constant.dart';
import 'package:djmanager/manager/services/token_helper.dart';

class EmployeeprofileService {
  Future<Employee> fetchEmployeeProfile() async {
    final token = await TokenHelper.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authorization token is missing");
    }

    final url = Uri.parse("$baseUrl/user");
    print("📡 GET $url");

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    print("📥 Response [${response.statusCode}]: ${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Employee.fromJson(data);
    } else if (response.statusCode == 401) {
      throw Exception("Unauthorized: Invalid token or session expired");
    } else {
      try {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        throw Exception(
          errorData['message'] ??
              'Failed to fetch profile. Status code: ${response.statusCode}',
        );
      } catch (_) {
        throw Exception(
          "Failed to fetch profile. Status code: ${response.statusCode}",
        );
      }
    }
  }

  Future<Map<String, dynamic>> editEmployeeProfile({
  required String name,
  String? phone,
  String? dob,
  String? gender,
  String? address,
  String? city,
  String? state,
  String? pincode,
  String? designation,
  int? salary,
  String? idProofType,
  String? idProofNo,
  XFile? profilePhoto,
}) async {
  final token = await TokenHelper.getToken();
  if (token == null || token.isEmpty) {
    throw Exception("Authorization token is missing");
  }

  final url = Uri.parse("$baseUrl/user/profile");
  print("📡 POST $url");

  var request = http.MultipartRequest('POST', url)
    ..headers['Accept'] = 'application/json'
    ..headers['Authorization'] = 'Bearer $token'
    ..fields['name'] = name;

  if (phone != null) request.fields['phone'] = phone;
  if (dob != null) request.fields['dob'] = dob;
  if (gender != null) request.fields['gender'] = gender;
  if (address != null) request.fields['address'] = address;
  if (city != null) request.fields['city'] = city;
  if (state != null) request.fields['state'] = state;
  if (pincode != null) request.fields['pincode'] = pincode;
  if (designation != null) request.fields['designation'] = designation;
  if (salary != null) request.fields['salary'] = salary.toString();
  if (idProofType != null) request.fields['id_proof_type'] = idProofType;
  if (idProofNo != null) request.fields['id_proof_no'] = idProofNo;
  if (profilePhoto != null) {
    request.files.add(
      await http.MultipartFile.fromPath('profile_photo', profilePhoto.path),
    );
  }

  print("📤 Request fields: ${request.fields}");
  if (profilePhoto != null) {
    print("📤 Profile photo: ${profilePhoto.path}");
  }

  final response = await request.send();
  final responseBody = await response.stream.bytesToString();

  print("📥 Response [${response.statusCode}]: $responseBody");

  if (response.statusCode == 200) {
    final Map<String, dynamic> data = jsonDecode(responseBody);
    if (data['message'] == 'Profile updated successfully') {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Profile update failed');
    }
  } else if (response.statusCode == 401) {
    throw Exception("Unauthorized: Invalid token or session expired");
  } else {
    throw Exception(
      "Failed to update profile. Status code: ${response.statusCode}",
    );
  }
}
}

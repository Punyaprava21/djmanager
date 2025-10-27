import 'dart:convert';

import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;

class UserController extends GetxController {
  var username = ''.obs;
  var profilePhotoUrl = ''.obs;

  Future<void> fetchUserData() async {
    // Example API call
    final response = await http.get(Uri.parse('your-api-endpoint/user'));
    final data = json.decode(response.body);
    username.value = data['username'] ?? 'DJ User';
    profilePhotoUrl.value = data['photoUrl'] ?? '';
  }
}
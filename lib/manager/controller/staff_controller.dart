import 'dart:convert';
import 'package:djmanager/manager/services/staffservice/staff_service.dart';
import 'package:djmanager/manager/services/staffservice/updatestaff_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class StaffController extends GetxController {
  final StaffService _staffService = StaffService();
  final UpdatestaffService _updateService = UpdatestaffService();
  final searchController = TextEditingController();
  final isSearching = false.obs;

  var staff = <Map<String, dynamic>>[].obs;
  var totalEmployees = 0.obs;
  var presentToday = 0.obs;
  var absentToday = 0.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStaffSummary();
  }

  Future<void> fetchStaffSummary() async {
    try {
      isLoading.value = true;
      print('📡 Fetching staff summary...');
      final data = await _staffService.getStaffSummary();
      print('📥 Staff summary response: ${jsonEncode(data)}');

      totalEmployees.value = data['total_employees'] ?? 0;
      presentToday.value = data['present_today'] ?? 0;
      absentToday.value = data['absent_today'] ?? 0;
      staff.value = List<Map<String, dynamic>>.from(data['employees'] ?? []);

      for (var member in staff) {
        member['name'] = member['name'] ?? 'N/A';
        member['email'] = member['email'] ?? 'N/A';
        member['phone'] = member['phone_no'] ?? 'N/A';
        member['role'] = member['designation'] ?? 'Staff';
        member['status'] = member['today_status'] ?? member['status'] ?? 'N/A';
        member['checkIn'] = member['check_in_time'] ?? 'N/A';
        member['password'] = member['password'] ?? 'Leave blank to keep unchanged';
        member['password_confirmation'] = member['password_confirmation'] ?? '';
        member['joining_date'] = member['joining_date'] ?? 'N/A';
        member['salary'] = member['salary']?.toString() ?? 'N/A';
        member['address'] = member['address'] ?? 'N/A';
        member['city'] = member['city'] ?? 'N/A';
        member['state'] = member['state'] ?? 'N/A';
        member['pincode'] = member['pincode']?.toString() ?? 'N/A';
        member['id_proof_type'] = member['id_proof_type'] ?? 'N/A';
        member['id_proof_no'] = member['id_proof_no'] ?? 'N/A';
        member['remarks'] = member['remarks'] ?? 'N/A';
        member['profile_photo'] = member['profile_photo'];
        member['dob'] = member['dob'] ?? 'N/A';
        member['gender'] = member['gender'] ?? 'N/A';

        switch (member['status'].toLowerCase()) {
          case 'present':
            member['statusColor'] = Colors.green;
            break;
          case 'absent':
            member['statusColor'] = Colors.red;
            break;
          default:
            member['statusColor'] = Colors.orange;
        }
      }
      print('✅ Staff list updated: ${staff.length} members');
      staff.refresh();
    } catch (e) {
      print('❌ Error fetching staff summary: $e');
      Get.snackbar(
        "Error",
        "Failed to fetch staff: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      staff.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredStaff {
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return staff.toList();
    print('🔍 Filtering staff with query: $query');
    return staff.where((member) {
      final name = member['name']?.toString().toLowerCase() ?? '';
      final id = member['id']?.toString().toLowerCase() ?? '';
      final role = member['role']?.toString().toLowerCase() ?? '';
      final phone = member['phone']?.toString().toLowerCase() ?? '';
      final checkIn = member['checkIn']?.toString().toLowerCase() ?? '';
      return name.contains(query) ||
          id.contains(query) ||
          role.contains(query) ||
          phone.contains(query) ||
          checkIn.contains(query);
    }).toList();
  }

  Future<void> updateStaff({
    required int id,
    required String name,
    required String email,
    required String phone,
    String? password,
    String? passwordConfirmation,
    required String designation,
    required String status,
    String? dob,
    String? gender,
    String? salary,
    String? joiningDate,
    String? address,
    String? city,
    String? state,
    String? pincode,
    String? idProofType,
    String? idProofNo,
    String? remarks,
  }) async {
    try {
      isLoading.value = true;

      final updatedData = {
        "name": name,
        "email": email,
        "phone_no": phone,
        if (password != null && password.isNotEmpty) "password": password,
        if (passwordConfirmation != null && passwordConfirmation.isNotEmpty)
          "password_confirmation": passwordConfirmation,
        "designation": designation,
        "status": status,
        "dob": dob?.isEmpty ?? true ? null : dob,
        "gender": gender?.isEmpty ?? true ? null : gender,
        "salary": salary?.isEmpty ?? true ? null : salary,
        "joining_date": joiningDate?.isEmpty ?? true ? null : joiningDate,
        "address": address?.isEmpty ?? true ? null : address,
        "city": city?.isEmpty ?? true ? null : city,
        "state": state?.isEmpty ?? true ? null : state,
        "pincode": pincode?.isEmpty ?? true ? null : pincode,
        "id_proof_type": idProofType?.isEmpty ?? true ? null : idProofType,
        "id_proof_no": idProofNo?.isEmpty ?? true ? null : idProofNo,
        "remarks": remarks?.isEmpty ?? true ? null : remarks,
      };

      print('📡 Updating staff with data: ${jsonEncode(updatedData)}');
      final response = await _updateService.updateStaff(id: id, data: updatedData);
      print('📥 Update response: $response');

      final index = staff.indexWhere((member) => member['id'] == id);
      if (index != -1) {
        staff[index] = {
          ...staff[index],
          ...updatedData,
          'id': id,
          'role': updatedData['designation'] ?? staff[index]['role'],
          'phone': updatedData['phone_no'] ?? staff[index]['phone'],
          'status': updatedData['status'] ?? staff[index]['status'],
         'statusColor': (updatedData['status'] as String?)?.toLowerCase() == 'present' ? Colors.green : Colors.red,
        };
        staff.refresh();
      }

      await fetchStaffSummary();

      Get.snackbar(
        "Success",
        "Staff updated successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('❌ Error updating staff: $e');
      Get.snackbar(
        "Error",
        "Failed to update staff: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteStaff(int id) async {
    try {
      isLoading.value = true;
      await _updateService.deleteStaff(id: id);
      staff.removeWhere((element) => element['id'] == id);
      staff.refresh();
      Get.snackbar(
        "Deleted",
        "Staff deleted successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('❌ Error deleting staff: $e');
      Get.snackbar(
        "Error",
        "Failed to delete staff: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      searchController.clear();
      staff.refresh();
    }
  }

  void shareStaffList() {
    final staffList = filteredStaff
        .map(
          (m) =>
              'ID: ${m['id']}\nName: ${m['name']}\nRole: ${m['role']}\nStatus: ${m['status']}\nPhone: ${m['phone']}\nCheck-in: ${m['checkIn']}\n',
        )
        .join('\n');
    Share.share('Staff List:\n\n$staffList', subject: 'Team Status');
  }
}
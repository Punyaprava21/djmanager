import 'package:djmanager/manager/services/managersalaryslip/managerslaryservice.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SalarySlipsManagerController extends GetxController {
  final SalaryService _service = SalaryService();
  var salarySlips = <SalarySlip>[].obs;
  var isLoading = false.obs;
  var downloadingSlipId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSalarySlips();
  }

  Future<void> fetchSalarySlips() async {
    try {
      isLoading.value = true;
      final slips = await _service.getSalarySlips();
      salarySlips.assignAll(slips);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch salary slips: $e',
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadSlip(int id) async {
    try {
      downloadingSlipId.value = id;
      await _service.downloadSalarySlip(id);
      Get.snackbar(
        'Success',
        'Salary slip downloaded and opened',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to download salary slip: $e',
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      downloadingSlipId.value = 0;
    }
  }
}
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class SalarySlip {
  final int id;
  final int employeeId;
  final String month;
  final int year;
  final double basicSalary;
  final double allowances;
  final double deductions;
  final double netSalary;
  final String status;
  final String createdAt;
  final String? downloadUrl;

  SalarySlip({
    required this.id,
    required this.employeeId,
    required this.month,
    required this.year,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    required this.netSalary,
    required this.status,
    required this.createdAt,
    this.downloadUrl,
  });

  factory SalarySlip.fromJson(Map<String, dynamic> json) {
    return SalarySlip(
      id: json['id'] ?? 0,
      employeeId: json['employee_id']?.toInt() ?? 0,
      month: json['month'] ?? '',
      year: json['year']?.toInt() ?? 0,
      basicSalary:
          double.tryParse(json['basic_salary']?.toString() ?? '0.0') ?? 0.0,
      allowances:
          double.tryParse(json['allowances']?.toString() ?? '0.0') ?? 0.0,
      deductions:
          double.tryParse(json['deductions']?.toString() ?? '0.0') ?? 0.0,
      netSalary:
          double.tryParse(json['net_salary']?.toString() ?? '0.0') ?? 0.0,
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
      downloadUrl: json['download_url'],
    );
  }
}

Future<List<SalarySlip>> getSalarySlips({String? token}) async {
  token ??= await TokenHelper.getToken();
  if (token == null || token.isEmpty) {
    throw Exception("Token not found. Please login again.");
  }
  final uri = Uri.parse('$baseUrl/salary-slips');
  try {
    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 30));
    debugPrint("➡️ Fetching salary slips: $uri");
    debugPrint("➡️ Status code: ${response.statusCode}");
    debugPrint("➡️ Response body: ${response.body}");
    final responseData = json.decode(response.body);
    if (response.statusCode == 200 ||
        (responseData['data'] != null && responseData['success'] == true)) {
      final List<dynamic> slipsData =
          responseData['data']['data'] ?? responseData['data'] ?? [];
      return slipsData.map((json) => SalarySlip.fromJson(json)).toList();
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to fetch salary slips',
      );
    }
  } catch (e) {
    debugPrint("❌ Error fetching salary slips: $e");
    throw Exception('Failed to fetch salary slips: $e');
  }
}

// Fetch details of a specific salary slip
Future<SalarySlip> getSalarySlipDetails(int id, {String? token}) async {
  token ??= await TokenHelper.getToken();

  if (token == null || token.isEmpty) {
    throw Exception("Token not found. Please login again.");
  }

  final uri = Uri.parse('$baseUrl/salary-slips/$id');
  try {
    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 30));

    debugPrint("➡️ Fetching salary slip details: $uri");
    debugPrint("➡️ Status code: ${response.statusCode}");
    debugPrint("➡️ Response body: ${response.body}");

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      return SalarySlip.fromJson(responseData['data'] ?? responseData);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(
        errorData['message'] ?? 'Failed to fetch salary slip details',
      );
    }
  } catch (e) {
    debugPrint("❌ Error fetching salary slip details: $e");
    throw Exception('Failed to fetch salary slip details: $e');
  }
}

class SalaryService {
  Future<void> downloadSalarySlip(int id) async {
    final url = Uri.parse(
      'https://admin.bhadraneemusic.com/api/salary-slips/$id/download',
    );
    print("➡️ Downloading salary slip: $url");

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/pdf', // Explicitly request PDF content
        'Authorization':
            'Bearer ${await TokenHelper.getToken()}', // Add token authentication
      },
    );

    print("➡️ Status code: ${response.statusCode}");

    if (response.statusCode == 200) {
      // Get the temporary directory
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/salary_slip_$id.pdf';

      // Write the PDF binary data to a file
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      print("✅ PDF saved at: $filePath");

      // Open the PDF file
      await OpenFilex.open(filePath);
    } else {
      throw Exception(
        'Failed to download salary slip (status: ${response.statusCode})',
      );
    }
  }
}

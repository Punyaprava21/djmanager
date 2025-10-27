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
      employeeId: int.tryParse(json['employee_id']?.toString() ?? '0') ?? 0,
      month: json['month'] ?? '',
      year: int.tryParse(json['year']?.toString() ?? '0') ?? 0,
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

class SalaryService {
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

  Future<void> downloadSalarySlip(int id) async {
    final url = Uri.parse(
      'https://admin.bhadraneemusic.com/api/salary-slips/$id/download',
    );
    print("➡️ Downloading salary slip: $url");

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/pdf',
        'Authorization': 'Bearer ${await TokenHelper.getToken()}',
      },
    );

    print("➡️ Status code: ${response.statusCode}");

    if (response.statusCode == 200) {
      // Verify content type
      if (response.headers['content-type']?.contains('application/pdf') ==
          true) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/salary_slip_$id.pdf';
        print("➡️ Saving PDF to: $filePath");

        try {
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);
          print("✅ PDF saved successfully at: $filePath");

          // Check if file exists and is not empty
          if (await file.exists() && await file.length() > 0) {
            print("➡️ Attempting to open PDF...");
            final result = await OpenFilex.open(filePath);
            if (result.type != ResultType.done) {
              print("❌ Failed to open PDF: ${result.message}");
              throw Exception('Failed to open PDF: ${result.message}');
            }
            print("✅ PDF opened successfully");
          } else {
            print("❌ File is empty or does not exist");
            throw Exception('PDF file is empty or could not be created');
          }
        } catch (e) {
          print("❌ Error during file operation: $e");
          throw Exception('Error saving or opening PDF: $e');
        }
      } else {
        print("❌ Response is not a PDF: ${response.headers['content-type']}");
        throw Exception('Response is not a PDF file');
      }
    } else {
      print(
        "❌ Failed to download salary slip (status: ${response.statusCode})",
      );
      throw Exception(
        'Failed to download salary slip (status: ${response.statusCode})',
      );
    }
  }
}

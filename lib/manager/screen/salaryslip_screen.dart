import 'package:djmanager/manager/controller/managersalaryslip_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ManagerSalaryslipScreen extends StatelessWidget {
  const ManagerSalaryslipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SalarySlipsManagerController());
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 3,
        title: Text(
          'Salary Slips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDarkMode ? Colors.white : Colors.black87),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: isDarkMode ? Colors.white : Colors.black87),
            onPressed: () => controller.fetchSalarySlips(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  'Loading salary slips...',
                  style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
                ),
              ],
            ),
          );
        }

        if (controller.salarySlips.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 70, color: isDarkMode ? Colors.white54 : Colors.black45),
                const SizedBox(height: 16),
                Text(
                  'No salary slips found',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white54 : Colors.black45,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: controller.salarySlips.map((slip) {
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[850] : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode ? Colors.black38 : Colors.grey.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Month-Year & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${slip.month} ${slip.year}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          Chip(
                            label: Text(
                              slip.status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(context, slip.status),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            backgroundColor:
                                _getStatusColor(context, slip.status).withOpacity(0.2),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Salary Details
                      _buildDetailRow(context, 'Net Salary', slip.netSalary.toStringAsFixed(2)),
                      _buildDetailRow(context, 'Basic Salary', slip.basicSalary.toStringAsFixed(2)),
                      _buildDetailRow(context, 'Allowances', slip.allowances.toStringAsFixed(2)),
                      _buildDetailRow(context, 'Deductions', slip.deductions.toStringAsFixed(2)),
                      const SizedBox(height: 12),

                      Text(
                        'Created: ${DateFormat('dd MMM yyyy').format(DateTime.parse(slip.createdAt))}',
                        style: TextStyle(
                          color: isDarkMode ? Colors.white54 : Colors.black54,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Download Button
                      Align(
                        alignment: Alignment.centerRight,
                        child: Obx(() {
                          final isDownloading = controller.downloadingSlipId.value == slip.id;
                          return ElevatedButton.icon(
                            onPressed: isDownloading
                                ? null
                                : () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: isDarkMode ? Colors.grey[850] : Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12)),
                                        title: Text(
                                          'Confirm Download',
                                          style: TextStyle(
                                              color: isDarkMode ? Colors.white : Colors.black87),
                                        ),
                                        content: Text(
                                          'Do you want to download this salary slip?',
                                          style: TextStyle(
                                              color: isDarkMode ? Colors.white70 : Colors.black87),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: Text('Cancel',
                                                style: TextStyle(
                                                    color: isDarkMode
                                                        ? Colors.white70
                                                        : Colors.black87)),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            child: const Text(
                                              'Download',
                                              style: TextStyle(
                                                  color: Colors.redAccent,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      await controller.downloadSlip(slip.id);
                                    }
                                  },
                            icon: isDownloading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.download, color: Colors.white),
                            label: Text(
                              isDownloading ? 'Downloading...' : 'Download',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54)),
          Text(value, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    switch (status.toLowerCase()) {
      case 'generated':
        return isDarkMode ? Colors.redAccent[200]! : Colors.redAccent;
      case 'paid':
        return isDarkMode ? Colors.green[300]! : Colors.green;
      case 'pending':
        return isDarkMode ? Colors.orange[300]! : Colors.orange;
      default:
        return isDarkMode ? Colors.grey[400]! : Colors.grey;
    }
  }
}

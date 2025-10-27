import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CreateSalarySlipScreen extends StatefulWidget {
  const CreateSalarySlipScreen({super.key});

  @override
  State<CreateSalarySlipScreen> createState() => _CreateSalarySlipScreenState();
}

class _CreateSalarySlipScreenState extends State<CreateSalarySlipScreen> {
  String? selectedEmployee;
  String? selectedMonth;
  String? selectedYear;

  final List<String> employees = [
    'John Doe (EMP001)',
    'Jane Smith (EMP002)',
    'Michael Johnson (EMP003)',
    'Sarah Williams (EMP004)',
    'David Brown (EMP005)',
  ];

  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final List<String> years = ['2023', '2024', '2025', '2026'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset('assets/images/bhadra.png', fit: BoxFit.contain),
        ),
        title: Text(
          "Create Salary Slip",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: isTablet ? 22 : 18,
            color: isDark ? Colors.white : Colors.grey[900],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Get.back(),
            icon: Icon(
              Icons.arrow_back,
              size: isTablet ? 18 : 16,
              color: Colors.redAccent,
            ),
            label: Text(
              "Back to List",
              style: GoogleFonts.poppins(
                fontSize: isTablet ? 14 : 13,
                color: Colors.redAccent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDark ? Colors.grey[800] : Colors.grey[200],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 24 : 16, // left
            isTablet ? 24 : 20, // top padding from AppBar
            isTablet ? 24 : 16, // right
            isTablet ? 24 : 16, // bottom
          ),
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 700 : double.infinity,
              ),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.all(isTablet ? 32 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.receipt_long,
                          color: Colors.redAccent,
                          size: isTablet ? 28 : 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "New Salary Slip",
                              style: GoogleFonts.poppins(
                                fontSize: isTablet ? 20 : 18,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.grey[900],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Create a salary slip for an individual employee",
                              style: GoogleFonts.poppins(
                                fontSize: isTablet ? 14 : 13,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Employee Dropdown
                  Text(
                    "Employee Details",
                    style: GoogleFonts.poppins(
                      fontSize: isTablet ? 15 : 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown(
                    hint: 'Select Employee',
                    value: selectedEmployee,
                    items: employees,
                    onChanged: (val) => setState(() => selectedEmployee = val),
                    isDark: isDark,
                    isTablet: isTablet,
                  ),

                  const SizedBox(height: 24),

                  // Period Selection
                  Text(
                    "Salary Period",
                    style: GoogleFonts.poppins(
                      fontSize: isTablet ? 15 : 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildDropdown(
                          hint: 'Month',
                          value: selectedMonth,
                          items: months,
                          onChanged: (val) =>
                              setState(() => selectedMonth = val),
                          isDark: isDark,
                          isTablet: isTablet,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: _buildDropdown(
                          hint: 'Year',
                          value: selectedYear,
                          items: years,
                          onChanged: (val) =>
                              setState(() => selectedYear = val),
                          isDark: isDark,
                          isTablet: isTablet,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: isDark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 16 : 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Cancel",
                          style: GoogleFonts.poppins(
                            fontSize: isTablet ? 15 : 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed:
                            selectedEmployee != null &&
                                selectedMonth != null &&
                                selectedYear != null
                            ? () {
                                // Generate action
                              }
                            : null,
                        icon: Icon(
                          Icons.check_circle_outline,
                          size: isTablet ? 20 : 18,
                        ),
                        label: Text(
                          "Generate Slip",
                          style: GoogleFonts.poppins(
                            fontSize: isTablet ? 15 : 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: isDark
                              ? Colors.grey[800]
                              : Colors.grey[300],
                          disabledForegroundColor: isDark
                              ? Colors.grey[600]
                              : Colors.grey[500],
                          elevation: 2,
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 16 : 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required bool isDark,
    required bool isTablet,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: GoogleFonts.poppins(
          color: isDark ? Colors.grey[400] : Colors.grey[600],
          fontSize: isTablet ? 14 : 13,
        ),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem<String>(
              value: e,
              child: Text(
                e,
                style: GoogleFonts.poppins(fontSize: isTablet ? 15 : 14),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      hint: Text(
        hint,
        style: GoogleFonts.poppins(
          fontSize: isTablet ? 15 : 14,
          color: isDark ? Colors.grey[500] : Colors.grey[500],
        ),
      ),
      style: GoogleFonts.poppins(
        fontSize: isTablet ? 15 : 14,
        color: isDark ? Colors.white : Colors.black87,
      ),
      dropdownColor: isDark ? Colors.grey[800] : Colors.white,
      icon: Icon(
        Icons.keyboard_arrow_down,
        color: isDark ? Colors.grey[400] : Colors.grey[600],
      ),
    );
  }
}

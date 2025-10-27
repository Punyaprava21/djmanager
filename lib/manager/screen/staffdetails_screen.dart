import 'dart:convert';
import 'package:djmanager/manager/controller/staff_controller.dart';
import 'package:djmanager/manager/services/staffservice/updatestaff_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class StaffDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> member;
  final UpdatestaffService _staffService = UpdatestaffService();

  StaffDetailsScreen({super.key, required this.member});

  Future<void> _deleteStaff(BuildContext context, bool isDark) async {
    final id = member['id'];

    if (id == null) {
      Get.snackbar("Error", "Invalid staff ID");
      return;
    }

    // Confirm before delete
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          "Delete Staff",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          "Are you sure you want to delete this staff?",
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
        actions: [
          TextButton(
            child: Text(
              "Cancel",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
            onPressed: () => Get.back(result: false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "Delete",
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            onPressed: () => Get.back(result: true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _staffService.deleteStaff(id: id);

      Get.back();
      Get.snackbar(
        "Deleted",
        "Staff removed successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withOpacity(0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.delete, color: Colors.white),
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final expenseHistory =
        (member['expenseHistory'] as List<Map<String, dynamic>>?) ?? [];
    final attendanceHistory =
        (member['attendanceHistory'] as List<Map<String, dynamic>>?) ?? [];

    final totalExpenses = expenseHistory.fold<double>(
      0,
      (sum, item) =>
          sum +
          (double.tryParse(item['amount']?.replaceAll('₹', '') ?? '0') ?? 0),
    );

    final attendanceRate = attendanceHistory.isNotEmpty
        ? (attendanceHistory.where((a) => a['status'] == 'Present').length /
              attendanceHistory.length *
              100)
        : 0.0;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: true,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Image.asset(
            "assets/images/bhadra.png",
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          "Staff Details",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: true,
        elevation: 4,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              Get.to(() => EditStaffScreen(member: member));
            },

            icon: Icon(Icons.edit, color: Colors.redAccent, size: 22),
            tooltip: "Edit Staff",
          ),
          IconButton(
            onPressed: () => _deleteStaff(context, isDark),
            icon: Icon(Icons.delete, color: Colors.redAccent, size: 22),
            tooltip: "Delete Staff",
          ),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _buildHeaderCard(isDark),
          const SizedBox(height: 10),
          _sectionTitle("Personal Info", isDark),
          _buildPersonalInfoCard(isDark),
          const SizedBox(height: 10),
          _sectionTitle("Expenses Summary", isDark),
          _buildExpensesCard(isDark, totalExpenses),
          const SizedBox(height: 10),
          _sectionTitle("Attendance Summary", isDark),
          _buildAttendanceCard(isDark, attendanceRate),
          const SizedBox(height: 100), // Adds space from bottom

        ],
        
      ),
      
    );

  }

  Widget _sectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey[300] : Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark) {
    return _card(
      isDark,
      Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.redAccent.withOpacity(0.1),
            backgroundImage: member['profileImage'] != null
                ? NetworkImage(member['profileImage'])
                : null,
            child: member['profileImage'] == null
                ? Text(
                    member['name']?[0].toUpperCase() ?? 'S',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member['name'] ?? "Unknown Staff",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  member['role'] ?? "Staff",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(member['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    member['status'] ?? "N/A",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(member['status']),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(bool isDark) {
    return _card(
      isDark,
      Column(
        children: [
          _detailRow(Icons.person, "Name", member['name'] ?? "N/A", isDark),
          _divider(isDark),
          _detailRow(Icons.email, "Email", member['email'] ?? "N/A", isDark),
          _divider(isDark),
          _detailRow(Icons.phone, "Phone", member['phone'] ?? "N/A", isDark),
          _divider(isDark),
          // _detailRow(
          //   Icons.lock,
          //   "Password",
          //   member['password'] != null && member['password'].isNotEmpty
          //       ? "********"
          //       : "Leave blank to keep unchange",
          //   isDark,
          // ),
          // _divider(isDark),
          // _detailRow(
          //   Icons.lock_outline,
          //   "Confirm Password",
          //   member['confirm_password'] != null &&
          //           member['confirm_password'].isNotEmpty
          //       ? "********"
          //       : "",
          //   isDark,
          // ),
          _divider(isDark),
          _detailRow(
            Icons.work,
            "Designation",
            member['role'] ?? "N/A",
            isDark,
          ),
          _divider(isDark),
          _detailRow(
            Icons.calendar_today,
            "dob",
            member['dob'] ?? "N/A",
            isDark,
          ),
          _divider(isDark),
          _detailRow(
            Icons.monetization_on,
            "Salary",
            member['salary'] ?? "N/A",
            isDark,
          ),

          _divider(isDark),
          _detailRow(Icons.home, "Address", member['address'] ?? "N/A", isDark),
          _divider(isDark),
          _detailRow(
            Icons.location_city,
            "City",
            member['city'] ?? "N/A",
            isDark,
          ),
          _divider(isDark),
          _detailRow(Icons.map, "State", member['state'] ?? "N/A", isDark),
          _divider(isDark),
          _detailRow(Icons.pin, "Pincode", member['pincode'] ?? "N/A", isDark),
          _divider(isDark),
          _detailRow(
            Icons.card_membership,
            "ID Proof Type",
            member['id_proof_type'] ?? "N/A",
            isDark,
          ),
          _divider(isDark),
          _detailRow(
            Icons.confirmation_num,
            "ID Proof Number",
            member['id_proof_no'] ?? "N/A",
            isDark,
          ),
          _divider(isDark),
          _detailRow(Icons.note, "Remarks", member['remarks'] ?? "N/A", isDark),
        ],
      ),
    );
  }

  Widget _buildExpensesCard(bool isDark, double totalExpenses) {
    return _card(
      isDark,
      _detailRow(
        Icons.money,
        "Total Expenses",
        "₹${totalExpenses.toStringAsFixed(0)}",
        isDark,
        color: Colors.redAccent,
      ),
    );
  }

  Widget _buildAttendanceCard(bool isDark, double attendanceRate) {
    return _card(
      isDark,
      _detailRow(
        Icons.check_circle,
        "Attendance Rate",
        "${attendanceRate.toStringAsFixed(0)}%",
        isDark,
        color: Colors.green,
      ),
    );
  }

  Widget _card(bool isDark, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      color: isDark ? Colors.grey[700] : Colors.grey[300],
      thickness: 0.6,
      height: 10,
    );
  }

  Widget _detailRow(
    IconData icon,
    String title,
    String value,
    bool isDark, {
    Color? color,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color ?? (isDark ? Colors.white : Colors.black87),
          ),
        ),
        
      ],
    );
    
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case "active":
      case "present":
        return Colors.green;
      case "inactive":
      case "absent":
        return Colors.red;
      default:
        return Colors.grey;
    }
    
  }
  
}

class EditStaffScreen extends StatelessWidget {
  final Map<String, dynamic> member;

  EditStaffScreen({super.key, required this.member});

  // Controllers for editing fields
  final UpdatestaffService _updateService = UpdatestaffService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final roleController = TextEditingController();
  final statusController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final joiningDateController = TextEditingController();
  final salaryController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final pincodeController = TextEditingController();
  final idProofNumberController = TextEditingController();
  final remarksController = TextEditingController();

  // Dropdown for id_proof_type
  final validIdProofTypes = ['Aadhar', 'PAN', 'Voter ID', 'Driving License'];
  final RxString selectedIdProofType = ''.obs;
  final validStatuses = ['Present', 'Absent'];
  final RxString selectedStatus = ''.obs;

  @override
  Widget build(BuildContext context) {
    // Initialize controllers with member data
    nameController.text = member['name'] ?? '';
    emailController.text = member['email'] ?? '';
    phoneController.text = member['phone'] ?? '';
    roleController.text = member['role'] ?? 'Staff';
    statusController.text = member['status'] ?? 'Active';
    passwordController.text = '';
    confirmPasswordController.text = '';
    joiningDateController.text = member['joining_date'] ?? '';
    salaryController.text = member['salary']?.toString() ?? '';
    addressController.text = member['address'] ?? '';
    cityController.text = member['city'] ?? '';
    stateController.text = member['state'] ?? '';
    pincodeController.text = member['pincode']?.toString() ?? '';
    idProofNumberController.text = member['id_proof_no'] ?? '';
    remarksController.text = member['remarks'] ?? '';

    // Initialize dropdown with valid id_proof_type
    selectedIdProofType.value =
        validIdProofTypes.contains(member['id_proof_type'])
        ? member['id_proof_type']
        : validIdProofTypes.first;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Image.asset(
            "assets/images/bhadra.png",
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          "Edit Staff",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(isDark),
              const SizedBox(height: 10),
              _sectionTitle("Edit Personal Info", isDark),
              _buildEditForm(isDark),
              const SizedBox(height: 24),
              _buildSaveButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey[300] : Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark) {
    return _card(
      isDark,
      Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.redAccent.withOpacity(0.1),
            backgroundImage: member['profile_photo'] != null
                ? NetworkImage(
                    "https://test.dailyodianews.in/api/employees/${member['profile_photo']}",
                  )
                : null,
            child: member['profile_photo'] == null
                ? Text(
                    member['name']?[0].toUpperCase() ?? 'S',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nameController.text,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  roleController.text,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(bool isDark) {
    return _card(
      isDark,
      Column(
        children: [
          _buildTextField(
            controller: nameController,
            label: 'Name',
            icon: Icons.person,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: emailController,
            label: 'Email',
            icon: Icons.email,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: phoneController,
            label: 'Phone',
            icon: Icons.phone,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: roleController,
            label: 'Role / Designation',
            icon: Icons.work,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          Obx(
            () => DropdownButtonFormField<String>(
              value: selectedStatus.value.isEmpty
                  ? validStatuses.first
                  : selectedStatus.value,
              decoration: InputDecoration(
                labelText: 'Status',
                labelStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                prefixIcon: Icon(Icons.info, color: Colors.redAccent, size: 18),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              items: validStatuses.map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(
                    status,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                selectedStatus.value = value!;
              },
            ),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: joiningDateController,
            label: 'Joining Date',
            icon: Icons.calendar_today,
            isDark: isDark,
            onTap: () async {
              final date = await showDatePicker(
                context: Get.context!,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2030),
              );
              if (date != null) {
                joiningDateController.text =
                    "${date.day}-${date.month}-${date.year}";
              }
            },
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: salaryController,
            label: 'Salary',
            icon: Icons.monetization_on,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: addressController,
            label: 'Address',
            icon: Icons.home,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: cityController,
            label: 'City',
            icon: Icons.location_city,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: stateController,
            label: 'State',
            icon: Icons.map,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: pincodeController,
            label: 'Pincode',
            icon: Icons.pin,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          Obx(
            () => DropdownButtonFormField<String>(
              value: selectedIdProofType.value.isEmpty
                  ? validIdProofTypes.first
                  : selectedIdProofType.value,
              decoration: InputDecoration(
                labelText: 'ID Proof Type',
                labelStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                prefixIcon: Icon(
                  Icons.credit_card,
                  color: Colors.redAccent,
                  size: 18,
                ),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              items: validIdProofTypes.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(
                    type,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                selectedIdProofType.value = value!;
              },
            ),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: idProofNumberController,
            label: 'ID Proof Number',
            icon: Icons.confirmation_number,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: remarksController,
            label: 'Remarks / Notes',
            icon: Icons.notes,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    bool obscureText = false,
    VoidCallback? onTap,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      onTap: onTap,
      readOnly: onTap != null,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        prefixIcon: Icon(icon, color: Colors.redAccent, size: 18),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildSaveButton(bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: () async {
          final id = member['id'];

          if (id == null) {
            Get.snackbar(
              'Error',
              'Invalid staff ID',
              backgroundColor: Colors.redAccent.withOpacity(0.9),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.error, color: Colors.white),
              duration: const Duration(seconds: 3),
            );
            return;
          }

          // Basic validation for required fields
          if (nameController.text.trim().isEmpty) {
            Get.snackbar(
              'Error',
              'Name is required',
              backgroundColor: Colors.redAccent.withOpacity(0.9),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.error, color: Colors.white),
              duration: const Duration(seconds: 3),
            );
            return;
          }

          if (!validIdProofTypes.contains(selectedIdProofType.value)) {
            Get.snackbar(
              'Error',
              'Please select a valid ID Proof Type (e.g., Aadhar, PAN)',
              backgroundColor: Colors.redAccent.withOpacity(0.9),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.error, color: Colors.white),
              duration: const Duration(seconds: 3),
            );
            return;
          }

          // Validate password match if provided
          if (passwordController.text.trim().isNotEmpty &&
              passwordController.text.trim() !=
                  confirmPasswordController.text.trim()) {
            Get.snackbar(
              'Error',
              'Password and Confirm Password must match',
              backgroundColor: Colors.redAccent.withOpacity(0.9),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.error, color: Colors.white),
              duration: const Duration(seconds: 3),
            );
            return;
          }

          // Prepare data for update
          final updatedData = {
            "name": nameController.text.trim(),
            "email": emailController.text.trim(),
            "phone_no": phoneController.text.trim(),
            if (passwordController.text.trim().isNotEmpty)
              "password": passwordController.text.trim(),
            if (confirmPasswordController.text.trim().isNotEmpty)
              "password_confirmation": confirmPasswordController.text.trim(),
            "designation": roleController.text.trim(),
            "status": selectedStatus.value,

            "joining_date":
                joiningDateController.text.trim().isEmpty ||
                    joiningDateController.text.trim() == "N/A"
                ? null
                : joiningDateController.text.trim(),
            "salary":
                salaryController.text.trim().isEmpty ||
                    salaryController.text.trim() == "N/A"
                ? null
                : salaryController.text.trim(),
            "address":
                addressController.text.trim().isEmpty ||
                    addressController.text.trim() == "N/A"
                ? null
                : addressController.text.trim(),
            "city":
                cityController.text.trim().isEmpty ||
                    cityController.text.trim() == "N/A"
                ? null
                : cityController.text.trim(),
            "state":
                stateController.text.trim().isEmpty ||
                    stateController.text.trim() == "N/A"
                ? null
                : stateController.text.trim(),
            "pincode":
                pincodeController.text.trim().isEmpty ||
                    pincodeController.text.trim() == "N/A"
                ? null
                : pincodeController.text.trim(),
            "id_proof_type": selectedIdProofType.value,
            "id_proof_no":
                idProofNumberController.text.trim().isEmpty ||
                    idProofNumberController.text.trim() == "N/A"
                ? null
                : idProofNumberController.text.trim(),
            "remarks":
                remarksController.text.trim().isEmpty ||
                    remarksController.text.trim() == "N/A"
                ? null
                : remarksController.text.trim(),
          };

          try {
            // Log payload for debugging
            print('Sending updated data: ${jsonEncode(updatedData)}');

            // Show loading snackbar
            Get.snackbar(
              'Updating...',
              'Please wait',
              showProgressIndicator: true,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: isDark ? Colors.grey[800] : Colors.white,
              colorText: isDark ? Colors.white : Colors.black87,
              duration: const Duration(seconds: 5),
            );

            // Call API
            final response = await _updateService.updateStaff(
              id: id,
              data: updatedData,
            );

            Get.closeAllSnackbars();
            Get.snackbar(
              'Success',
              'Staff details have been updated',
              backgroundColor: isDark ? Colors.grey[800] : Colors.white,
              colorText: isDark ? Colors.white : Colors.black87,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.check_circle, color: Colors.redAccent),
              duration: const Duration(seconds: 2),
            );

            // Refresh staff list
            final staffController = Get.find<StaffController>();
            await staffController.fetchStaffSummary();
            Get.back(); // instead of Get.off
          } catch (e) {
            String errorMessage = e.toString();
            if (e.toString().contains('422')) {
              try {
                final responseData = jsonDecode(
                  e.toString().split('Exception: ')[1],
                );
                final errors = responseData['errors'] as Map<String, dynamic>?;
                if (errors != null) {
                  errorMessage = errors.values
                      .expand((e) => e as List)
                      .join('\n');
                }
              } catch (_) {
                errorMessage = e.toString();
              }
            }
            Get.closeAllSnackbars();
            Get.snackbar(
              'Error',
              errorMessage,
              backgroundColor: Colors.redAccent.withOpacity(0.9),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
              icon: const Icon(Icons.error, color: Colors.white),
              duration: const Duration(seconds: 5),
            );
          }
        },
        icon: const Icon(Icons.save, color: Colors.white, size: 22),
        label: Text(
          'Save Changes',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _card(bool isDark, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

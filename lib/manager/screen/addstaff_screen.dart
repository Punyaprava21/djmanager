import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:djmanager/manager/controller/addstaff_controller.dart';

class AddStaffScreen extends StatelessWidget {
  AddStaffScreen({super.key});

  final AddStaffController controller = Get.put(AddStaffController());

  final List<String> genders = ["Male", "Female", "Other"];
  final List<String> idProofTypes = [
    "Aadhaar",
    "PAN",
    "Voter ID",
    "Driving License",
    "Passport",
  ];
  final List<String> designations = [
    "DJ",
    "Lightman",
    "Sound Operator",
    "Manager",
    "Helper",
  ];
  final List<String> salaryTypes = ["Monthly", "Weekly", "Per Event"];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Add Staff",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(
        () => Stack(
          children: [
            Form(
              key: controller.formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Profile Photo", isDark),
                    const SizedBox(height: 8),
                    Center(
                      child: GestureDetector(
                        onTap: controller.pickImage,
                        child: Container(
                          height: 100,
                          width: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[800] : Colors.grey[200],
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: isDark
                                  ? Colors.grey[600]!
                                  : Colors.grey[400]!,
                            ),
                          ),
                          child: controller.selectedImage.value == null
                              ? const Icon(
                                  Icons.add_a_photo,
                                  color: Colors.redAccent,
                                  size: 40,
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    controller.selectedImage.value!,
                                    fit: BoxFit.cover,
                                    height: 100,
                                    width: 100,
                                    alignment: Alignment.center,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle("Personal Details", isDark),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.nameController,
                      label: "Full Name",
                      icon: Icons.person,
                      isDark: isDark,
                      validator: (v) =>
                          v!.isEmpty ? "Please enter staff name" : null,
                    ),
                    const SizedBox(height: 8),

                    _buildTextField(
                      controller: controller.passwordController,
                      label: "Password",
                      icon: Icons.password,
                      isDark: isDark,
                      validator: (v) =>
                          v!.isEmpty ? "Please enter staff name" : null,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.confirmationPasswordController,
                      label: "Confirmation Password",
                      icon: Icons.password,
                      isDark: isDark,
                      validator: (v) =>
                          v!.isEmpty ? "Please enter staff name" : null,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.phoneController,
                      label: "Phone Number",
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      isDark: isDark,
                      validator: (v) =>
                          v!.isEmpty ? "Please enter phone number" : null,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.emailController,
                      label: "Email Address (Optional)",
                      icon: Icons.email,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.dobController,
                      label: "Date of Birth",
                      icon: Icons.calendar_today,
                      readOnly: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2000),
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          controller.dobController.text =
                              "${picked.day}/${picked.month}/${picked.year}";
                        }
                      },
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => _buildDropdown(
                        label: "Gender",
                        value: controller.gender.value.isEmpty
                            ? null
                            : controller.gender.value,
                        items: genders,
                        isDark: isDark,
                        onChanged: (v) => controller.gender.value = v!,
                        icon: Icons.group,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle("Address & ID Proof", isDark),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.addressController,
                      label: "Address",
                      icon: Icons.home,
                      maxLines: 2,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.cityController,
                      label: "City",
                      icon: Icons.location_city,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.stateController,
                      label: "State",
                      icon: Icons.map,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.pincodeController,
                      label: "Pincode",
                      icon: Icons.pin_drop,
                      keyboardType: TextInputType.number,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => _buildDropdown(
                        label: "ID Proof Type",
                        value: controller.idProofType.value.isEmpty
                            ? null
                            : controller.idProofType.value,
                        items: idProofTypes,
                        isDark: isDark,
                        onChanged: (v) => controller.idProofType.value = v!,
                        icon: Icons.badge,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.idNumberController,
                      label: "ID Proof Number",
                      icon: Icons.numbers,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle("Work Information", isDark),
                    const SizedBox(height: 8),
                    Obx(
                      () => _buildDropdown(
                        label: "Designation / Role",
                        value: controller.designation.value.isEmpty
                            ? null
                            : controller.designation.value,
                        items: designations,
                        isDark: isDark,
                        onChanged: (v) => controller.designation.value = v!,
                        icon: Icons.work,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.salaryController,
                      label: "Salary",
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => _buildDropdown(
                        label: "Salary Type",
                        value: controller.salaryType.value.isEmpty
                            ? null
                            : controller.salaryType.value,
                        items: salaryTypes,
                        isDark: isDark,
                        onChanged: (v) => controller.salaryType.value = v!,
                        icon: Icons.monetization_on,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle("Other", isDark),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: controller.remarksController,
                      label: "Remarks / Notes",
                      icon: Icons.note,
                      maxLines: 2,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.submitStaff,
                        child: controller.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                "Add Staff",
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            if (controller.isLoading.value)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.poppins(
        fontSize: 12,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          fontSize: 12,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        prefixIcon: Icon(icon, color: Colors.redAccent, size: 18),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required bool isDark,
    required IconData icon,
    String? value,
    Function(String?)? onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.redAccent, size: 18),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
    );
  }
}

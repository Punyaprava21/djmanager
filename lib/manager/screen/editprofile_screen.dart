import 'package:djmanager/manager/controller/editmyprofile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class EditmyprofileScreen extends StatelessWidget {
  final controller = Get.put(EditmyprofileController());

  EditmyprofileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0.5,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
      ),
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      /// Profile Image with Camera Button
                      Stack(
                        children: [
                          Obx(
                            () => CircleAvatar(
                              radius: 65,
                              backgroundImage:
                                  controller.profileImage.value != null
                                  ? FileImage(controller.profileImage.value!)
                                  : const AssetImage('assets/placeholder.png')
                                        as ImageProvider,
                              backgroundColor: Colors.redAccent.withOpacity(
                                0.2,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                Get.bottomSheet(
                                  Container(
                                    color: isDark
                                        ? Colors.grey[900]
                                        : Colors.white,
                                    padding: const EdgeInsets.all(16),
                                    child: Wrap(
                                      children: [
                                        ListTile(
                                          leading: Icon(
                                            Icons.photo_library,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                          title: Text(
                                            "Gallery",
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                          onTap: () {
                                            controller.pickImageFromGallery();
                                            Get.back();
                                          },
                                        ),
                                        ListTile(
                                          leading: Icon(
                                            Icons.camera_alt,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                          title: Text(
                                            "Camera",
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                          onTap: () {
                                            controller.pickImageFromCamera();
                                            Get.back();
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              child: CircleAvatar(
                                radius: 22,
                                backgroundColor: Colors.redAccent,
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      /// Text Fields
                      _buildTextField(
                        controller: controller.nameController,
                        label: "Full Name",
                        icon: Icons.person,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: controller.emailController,
                        label: "Email",
                        icon: Icons.email,
                        isDark: isDark,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: controller.phoneController,
                        label: "Phone Number",
                        icon: Icons.phone,
                        isDark: isDark,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: controller.addressController,
                        label: "Address",
                        icon: Icons.home,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 14),

                      /// Read-only Fields
                      _buildReadOnlyField(
                        label: "Role",
                        value: controller.role.value,
                        icon: Icons.admin_panel_settings,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 14),
                      _buildReadOnlyField(
                        label: "Designation",
                        value: controller.designation.value,
                        icon: Icons.work,
                        isDark: isDark,
                      ),

                      const SizedBox(height: 28),

                      /// Save Button
                      SizedBox(
                        width: double.infinity,
                        child: Obx(
                          () => ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.redAccent,
                              elevation: 2,
                            ),
                            onPressed: controller.isLoading.value
                                ? null
                                : controller.saveProfile,
                            child: Text(
                              controller.isLoading.value
                                  ? "Saving..."
                                  : "Save Profile",
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  /// Normal Editable Field
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.redAccent),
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

  /// Read-only Field
  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
  }) {
    return TextField(
      controller: TextEditingController(text: value),
      enabled: false,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.redAccent),
        filled: true,
        fillColor: isDark ? Colors.grey[850] : Colors.grey[200],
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
}

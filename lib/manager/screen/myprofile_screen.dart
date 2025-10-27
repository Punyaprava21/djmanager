import 'package:djmanager/manager/controller/myprofile_controller.dart';
import 'package:djmanager/manager/screen/editprofile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class MyprofileScreen extends StatelessWidget {
  MyprofileScreen({super.key});

  final MyprofileController controller = Get.put(MyprofileController());

  @override
  Widget build(BuildContext context) {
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
          "My Profile",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.red),
            onPressed: () {
              Get.to(() => EditmyprofileScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                /// Profile Photo
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: controller.profileImage.value != null
                          ? FileImage(controller.profileImage.value!)
                          : const NetworkImage(
                                  "https://via.placeholder.com/150",
                                )
                                as ImageProvider,
                      backgroundColor: Colors.redAccent.withOpacity(0.2),
                      onBackgroundImageError: (_, __) =>
                          const Icon(Icons.error),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          Get.bottomSheet(
                            Container(
                              color: isDark ? Colors.grey[900] : Colors.white,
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

                const SizedBox(height: 16),
                Text(
                  controller.nameController.text.isEmpty
                      ? "No Name"
                      : controller.nameController.text,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  controller.emailController.text.isEmpty
                      ? "No Email"
                      : controller.emailController.text,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 32),

                /// Single Card with all details
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: isDark ? Colors.grey[850] : Colors.white,
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRow(
                          "Full Name",
                          controller.nameController.text,
                          Icons.person,
                          isDark,
                        ),
                        const Divider(),
                        _buildRow(
                          "Email",
                          controller.emailController.text,
                          Icons.email,
                          isDark,
                        ),
                        const Divider(),
                        _buildRow(
                          "Phone Number",
                          controller.phoneController.text,
                          Icons.phone,
                          isDark,
                        ),
                        const Divider(),
                        _buildRow(
                          "Address",
                          controller.addressController.text,
                          Icons.home,
                          isDark,
                        ),
                        const Divider(),
                        _buildRow(
                          "Role",
                          controller.role.value,
                          Icons.admin_panel_settings,
                          isDark,
                        ),
                        const Divider(),
                        _buildRow(
                          "Designation",
                          controller.designation.value,
                          Icons.work,
                          isDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRow(String label, String value, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, color: Colors.redAccent, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              Text(
                value.isEmpty ? "Not Provided" : value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

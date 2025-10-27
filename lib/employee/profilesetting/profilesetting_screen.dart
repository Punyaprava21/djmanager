import 'package:djmanager/employee/controller/profilesetting_controller.dart';
import 'package:djmanager/manager/models/employeeuser_model.dart';
import 'package:djmanager/manager/screen/cameracapture_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';

class ProfileSettingsScreen extends StatelessWidget {
  ProfileSettingsScreen({super.key});

  final EmployeeProfileController controller = Get.put(
    EmployeeProfileController(),
  );

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    XFile? newProfilePhoto;

    // Current date and time
    final now = DateTime.now();
    final formattedDateTime =
        DateFormat('hh:mm a, MMMM dd, yyyy').format(now) +
        ' IST'; // 02:14 PM IST, October 03, 2025

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile Settings',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode ? Colors.amberAccent : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Loading profile...',
                  style: GoogleFonts.poppins(
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }

        final Employee? profile = controller.employeeProfile.value;
        if (profile == null) {
          return Center(
            child: Text(
              'No profile data available',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          );
        }

        // Initialize controllers for edit dialog
        nameController.text = profile.name;
        phoneController.text = profile.phoneNo ?? '';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Photo
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.redAccent.withOpacity(0.2),
                      child: profile.profilePhoto != null
                          ? FutureBuilder<String?>(
                              future: TokenHelper.getToken(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const CircularProgressIndicator();
                                }
                                return ClipOval(
                                  child: Image.network(
                                    '$baseUrl${profile.profilePhoto}',
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    headers: {
                                      'Authorization':
                                          'Bearer ${snapshot.data}',
                                    },
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                          Icons.person,
                                          size: 50,
                                          color: isDarkMode
                                              ? Colors.grey[400]
                                              : Colors.grey[600],
                                        ),
                                  ),
                                );
                              },
                            )
                          : Icon(
                              Icons.person,
                              size: 50,
                              color: isDarkMode
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () async {
                          controller.clearCapturedImage();
                          await Get.to(() => const CameraCaptureScreen());
                          newProfilePhoto = controller.getCapturedImageFile();
                          if (newProfilePhoto != null) {
                            Get.snackbar(
                              'Success',
                              'Profile photo captured',
                              backgroundColor: Colors.green,
                              colorText: Colors.white,
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? Colors.redAccent
                                : Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Current Date and Time
              Center(
                child: Text(
                  'Last Updated: $formattedDateTime', // Displays 02:14 PM IST, October 03, 2025
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Profile Fields
              _buildField('Name', profile.name, isDarkMode),
              _buildField('Email', profile.email, isDarkMode),
              _buildField('Phone', profile.phoneNo ?? '--', isDarkMode),
              _buildField(
                'Date of Birth',
                profile.dob != null
                    ? DateFormat(
                        'yyyy-MM-dd',
                      ).format(DateTime.parse(profile.dob!))
                    : '--',
                isDarkMode,
              ),
              _buildField('Gender', profile.gender ?? '--', isDarkMode),
              _buildField('Address', profile.address ?? '--', isDarkMode),
              _buildField('City', profile.city ?? '--', isDarkMode),
              _buildField('State', profile.state ?? '--', isDarkMode),
              _buildField('Pincode', profile.pincode ?? '--', isDarkMode),
              _buildField(
                'Designation',
                profile.designation ?? '--',
                isDarkMode,
              ),
              _buildField(
                'Salary',
                profile.salary != null ? '₹${profile.salary}' : '--',
                isDarkMode,
              ),
              _buildField(
                'ID Proof Type',
                profile.idProofType ?? '--',
                isDarkMode,
              ),
              _buildField('ID Proof No', profile.idProofNo ?? '--', isDarkMode),
              const SizedBox(height: 24),
              // Edit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDarkMode
                        ? Colors.redAccent
                        : Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    newProfilePhoto = null;
                    await Get.dialog(
                      AlertDialog(
                        backgroundColor: isDarkMode
                            ? Colors.grey[900]
                            : Colors.white,
                        title: Text(
                          'Edit Profile',
                          style: GoogleFonts.poppins(
                            color: isDarkMode ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: nameController,
                                decoration: InputDecoration(
                                  labelText: 'Name',
                                  labelStyle: GoogleFonts.poppins(
                                    color: isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: isDarkMode
                                          ? Colors.grey[700]!
                                          : Colors.grey[300]!,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: isDarkMode
                                          ? Colors.redAccent
                                          : Colors.redAccent,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                style: GoogleFonts.poppins(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: phoneController,
                                decoration: InputDecoration(
                                  labelText: 'Phone',
                                  labelStyle: GoogleFonts.poppins(
                                    color: isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: isDarkMode
                                          ? Colors.grey[700]!
                                          : Colors.grey[300]!,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: isDarkMode
                                          ? Colors.amberAccent
                                          : Colors.redAccent,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                style: GoogleFonts.poppins(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () async {
                                  controller.clearCapturedImage();

                                  newProfilePhoto = controller
                                      .getCapturedImageFile();
                                  if (newProfilePhoto != null) {
                                    Get.snackbar(
                                      'Success',
                                      'Profile photo captured',
                                      backgroundColor: Colors.green,
                                      colorText: Colors.white,
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDarkMode
                                      ? Colors.amberAccent
                                      : Colors.redAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Capture New Photo',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(
                                color: isDarkMode
                                    ? Colors.amberAccent
                                    : Colors.redAccent,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              try {
                                await controller.editEmployeeProfile(
                                  name: nameController.text,
                                  phone: phoneController.text.isEmpty
                                      ? null
                                      : phoneController.text,
                                  profilePhoto: newProfilePhoto,
                                );
                                Get.back();
                                Get.snackbar(
                                  'Success',
                                  controller.statusMessage.value,
                                  backgroundColor: Colors.green,
                                  colorText: Colors.white,
                                );
                              } catch (e) {
                                Get.snackbar(
                                  'Error',
                                  controller.statusMessage.value,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            },
                            child: Text(
                              'Save',
                              style: GoogleFonts.poppins(
                                color: isDarkMode
                                    ? Colors.amberAccent
                                    : Colors.redAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    'Edit Profile',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              // Status Message
              Obx(
                () => controller.statusMessage.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          controller.statusMessage.value,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color:
                                controller.statusMessage.value.contains(
                                  'failed',
                                )
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildField(String label, String value, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

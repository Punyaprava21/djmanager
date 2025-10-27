import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:djmanager/employee/controller/profilesetting_controller.dart';
import 'package:djmanager/employee/employeeeditprofile/employeeeditprofile_screen.dart';
import 'package:djmanager/manager/models/employeeuser_model.dart';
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

        // Use profile.updatedAt if available, otherwise fallback to current time
        final formattedDateTime = profile.updatedAt != null
            ? DateFormat(
                'hh:mm a, MMMM dd, yyyy',
              ).format(DateTime.parse(profile.updatedAt!))
            : DateFormat('hh:mm a, MMMM dd, yyyy').format(DateTime.now()) +
                  ' IST';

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
                        onTap: () =>
                            Get.to(() => const EmployeeeditprofileScreen()),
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
              // Last Updated Time
              Center(
                child: Text(
                  'Last Updated: $formattedDateTime',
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
                  onPressed: () =>
                      Get.to(() => const EmployeeeditprofileScreen()),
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

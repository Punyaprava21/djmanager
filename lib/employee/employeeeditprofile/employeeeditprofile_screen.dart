import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:djmanager/employee/controller/profilesetting_controller.dart';
import 'package:djmanager/manager/models/employeeuser_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';

class EmployeeeditprofileScreen extends StatelessWidget {
  const EmployeeeditprofileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmployeeProfileController controller =
        Get.find<EmployeeProfileController>();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Text controllers for editable fields
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController dobController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController cityController = TextEditingController();
    final TextEditingController stateController = TextEditingController();
    final TextEditingController pincodeController = TextEditingController();
    final TextEditingController designationController = TextEditingController();
    final TextEditingController salaryController = TextEditingController();
    final TextEditingController idProofTypeController = TextEditingController();
    final TextEditingController idProofNoController = TextEditingController();
    final RxString gender = ''.obs; // For dropdown selection
    XFile? newProfilePhoto;

    // List of valid gender options
    const List<String> genderOptions = ['Male', 'Female', 'Other'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profile',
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

        // Initialize text controllers with current profile data
        nameController.text = profile.name;
        phoneController.text = profile.phoneNo ?? '';
        dobController.text = profile.dob ?? '';
        // Normalize gender to match dropdown options
        gender.value = genderOptions.firstWhere(
          (option) =>
              option.toLowerCase() == (profile.gender ?? '').toLowerCase(),
          orElse: () => '',
        );
        addressController.text = profile.address ?? '';
        cityController.text = profile.city ?? '';
        stateController.text = profile.state ?? '';
        pincodeController.text = profile.pincode ?? '';
        designationController.text = profile.designation ?? '';
        salaryController.text = profile.salary?.toString() ?? '';
        idProofTypeController.text = profile.idProofType ?? '';
        idProofNoController.text = profile.idProofNo ?? '';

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
                        onTap: () {
                          _showImageSourceDialog(context, (source) async {
                            await controller.pickImage(source);
                            newProfilePhoto = controller.getCapturedImageFile();
                            if (newProfilePhoto != null) {
                              Get.snackbar(
                                'Success',
                                'Profile photo selected',
                                backgroundColor: Colors.green,
                                colorText: Colors.white,
                              );
                            }
                          });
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
              // Name Field
              _buildTextField(
                controller: nameController,
                label: 'Name',
                isDarkMode: isDarkMode,
                validator: (value) =>
                    value!.isEmpty ? 'Name cannot be empty' : null,
              ),
              const SizedBox(height: 16),
              // Phone Field
              _buildTextField(
                controller: phoneController,
                label: 'Phone',
                isDarkMode: isDarkMode,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value!.isNotEmpty && !RegExp(r'^\d{10}$').hasMatch(value)
                    ? 'Enter a valid 10-digit phone number'
                    : null,
              ),
              const SizedBox(height: 16),
              // Date of Birth Field
              _buildTextField(
                controller: dobController,
                label: 'Date of Birth (YYYY-MM-DD)',
                isDarkMode: isDarkMode,
                readOnly: true,
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: dobController.text.isNotEmpty
                        ? DateTime.parse(dobController.text)
                        : DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (pickedDate != null) {
                    dobController.text = DateFormat(
                      'yyyy-MM-dd',
                    ).format(pickedDate);
                  }
                },
                validator: (value) =>
                    value!.isNotEmpty &&
                        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)
                    ? 'Enter a valid date (YYYY-MM-DD)'
                    : null,
              ),
              const SizedBox(height: 16),
              // Gender Field
              Obx(
                () => DropdownButtonFormField<String>(
                  value: gender.value.isNotEmpty ? gender.value : null,
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    labelStyle: GoogleFonts.poppins(
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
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
                        color: isDarkMode ? Colors.redAccent : Colors.redAccent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: genderOptions
                      .map(
                        (gender) => DropdownMenuItem(
                          value: gender,
                          child: Text(
                            gender,
                            style: GoogleFonts.poppins(
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    gender.value = value ?? '';
                    controller.statusMessage.value = '';
                  },
                  validator: (value) =>
                      value == null ? 'Please select a gender' : null,
                ),
              ),
              const SizedBox(height: 16),
              // Address Field
              _buildTextField(
                controller: addressController,
                label: 'Address',
                isDarkMode: isDarkMode,
              ),
              const SizedBox(height: 16),
              // City Field
              _buildTextField(
                controller: cityController,
                label: 'City',
                isDarkMode: isDarkMode,
              ),
              const SizedBox(height: 16),
              // State Field
              _buildTextField(
                controller: stateController,
                label: 'State',
                isDarkMode: isDarkMode,
              ),
              const SizedBox(height: 16),
              // Pincode Field
              _buildTextField(
                controller: pincodeController,
                label: 'Pincode',
                isDarkMode: isDarkMode,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(value)
                    ? 'Enter a valid 6-digit pincode'
                    : null,
              ),
              const SizedBox(height: 16),
              // Designation Field
              _buildTextField(
                controller: designationController,
                label: 'Designation',
                isDarkMode: isDarkMode,
              ),
              const SizedBox(height: 16),
              // Salary Field
              _buildTextField(
                controller: salaryController,
                label: 'Salary',
                isDarkMode: isDarkMode,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isNotEmpty && !RegExp(r'^\d+$').hasMatch(value)
                    ? 'Enter a valid salary'
                    : null,
              ),
              const SizedBox(height: 16),
              // ID Proof Type Field
              _buildTextField(
                controller: idProofTypeController,
                label: 'ID Proof Type',
                isDarkMode: isDarkMode,
              ),
              const SizedBox(height: 16),
              // ID Proof No Field
              _buildTextField(
                controller: idProofNoController,
                label: 'ID Proof No',
                isDarkMode: isDarkMode,
              ),
              const SizedBox(height: 24),
              // Save Button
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
                    if (nameController.text.isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Name cannot be empty',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    if (phoneController.text.isNotEmpty &&
                        !RegExp(r'^\d{10}$').hasMatch(phoneController.text)) {
                      Get.snackbar(
                        'Error',
                        'Enter a valid 10-digit phone number',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    if (dobController.text.isNotEmpty &&
                        !RegExp(
                          r'^\d{4}-\d{2}-\d{2}$',
                        ).hasMatch(dobController.text)) {
                      Get.snackbar(
                        'Error',
                        'Enter a valid date (YYYY-MM-DD)',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    if (gender.value.isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Please select a gender',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    if (pincodeController.text.isNotEmpty &&
                        !RegExp(r'^\d{6}$').hasMatch(pincodeController.text)) {
                      Get.snackbar(
                        'Error',
                        'Enter a valid 6-digit pincode',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    if (salaryController.text.isNotEmpty &&
                        !RegExp(r'^\d+$').hasMatch(salaryController.text)) {
                      Get.snackbar(
                        'Error',
                        'Enter a valid salary',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    try {
                      print(
                        "📤 Saving profile with: "
                        "name=${nameController.text}, "
                        "phone=${phoneController.text}, "
                        "dob=${dobController.text}, "
                        "gender=${gender.value}, "
                        "address=${addressController.text}, "
                        "city=${cityController.text}, "
                        "state=${stateController.text}, "
                        "pincode=${pincodeController.text}, "
                        "designation=${designationController.text}, "
                        "salary=${salaryController.text}, "
                        "idProofType=${idProofTypeController.text}, "
                        "idProofNo=${idProofNoController.text}, "
                        "profilePhoto=${newProfilePhoto?.path}",
                      );
                      await controller.editEmployeeProfile(
                        name: nameController.text,
                        phone: phoneController.text.isEmpty
                            ? null
                            : phoneController.text,
                        dob: dobController.text.isEmpty
                            ? null
                            : dobController.text,
                        gender: gender.value.isEmpty ? null : gender.value,
                        address: addressController.text.isEmpty
                            ? null
                            : addressController.text,
                        city: cityController.text.isEmpty
                            ? null
                            : cityController.text,
                        state: stateController.text.isEmpty
                            ? null
                            : stateController.text,
                        pincode: pincodeController.text.isEmpty
                            ? null
                            : pincodeController.text,
                        designation: designationController.text.isEmpty
                            ? null
                            : designationController.text,
                        salary: salaryController.text.isEmpty
                            ? null
                            : int.tryParse(salaryController.text),
                        idProofType: idProofTypeController.text.isEmpty
                            ? null
                            : idProofTypeController.text,
                        idProofNo: idProofNoController.text.isEmpty
                            ? null
                            : idProofNoController.text,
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
                    'Save Changes',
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required bool isDarkMode,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: isDarkMode ? Colors.redAccent : Colors.redAccent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        errorText: validator != null ? validator(controller.text) : null,
      ),
      style: GoogleFonts.poppins(
        color: isDarkMode ? Colors.white : Colors.black87,
      ),
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      // onChanged: (value) {
      //   controller.statusMessage.value = '';
      // },
    );
  }

  void _showImageSourceDialog(
    BuildContext context,
    Function(ImageSource) onSourceSelected,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        title: Text(
          'Select Image Source',
          style: GoogleFonts.poppins(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.camera_alt,
                color: isDarkMode ? Colors.amberAccent : Colors.redAccent,
              ),
              title: Text(
                'Take Selfie',
                style: GoogleFonts.poppins(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library,
                color: isDarkMode ? Colors.amberAccent : Colors.redAccent,
              ),
              title: Text(
                'Choose from Gallery',
                style: GoogleFonts.poppins(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              onTap: () {
                Get.back();
                onSourceSelected(ImageSource.gallery);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: isDarkMode ? Colors.amberAccent : Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

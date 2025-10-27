import 'package:djmanager/manager/screen/addstaff_screen.dart';
import 'package:djmanager/manager/controller/staff_controller.dart';
import 'package:djmanager/manager/screen/staffdetails_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class StaffScreen extends StatelessWidget {
  final StaffController controller = Get.put(StaffController());

  StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        title: Obx(
          () => controller.isSearching.value
              ? TextField(
                  controller: controller.searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search staff...',
                    border: InputBorder.none,
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  onChanged: (_) => controller.staff.refresh(),
                )
              : Text(
                  'Staff',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
        ),
        actions: [
          IconButton(
            icon: Obx(
              () => Icon(
                controller.isSearching.value ? Icons.close : Icons.search,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            onPressed: controller.toggleSearch,
          ),
          IconButton(
            icon: Icon(
              Icons.share,
              color: isDark ? Colors.white : Colors.black87,
            ),
            onPressed: controller.shareStaffList,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.fetchStaffSummary,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard(
                      'Total',
                      controller.totalEmployees.toString(),
                      Colors.blue,
                      isDark,
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Present',
                      controller.presentToday.toString(),
                      Colors.green,
                      isDark,
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Absent',
                      controller.absentToday.toString(),
                      Colors.redAccent,
                      isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (controller.filteredStaff.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No staff to display',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: controller.filteredStaff
                        .asMap()
                        .entries
                        .map((entry) => StaffCard(member: entry.value))
                        .toList(),
                  ),
              ],
            ),
          );
        }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.add),
        label: Text(
          "Add staff",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        onPressed: () {
          Get.to(() => AddStaffScreen());
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850]! : Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.1) : Colors.grey.shade200,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StaffCard extends StatelessWidget {
  final Map<String, dynamic> member;

  const StaffCard({super.key, required this.member});

  Color _getStripeColor(String status) {
    return status.toLowerCase() == 'present' ? Colors.green : Colors.redAccent;
  }

  IconData _getStaffIcon(String role) {
    switch (role.toLowerCase()) {
      case "driver":
        return Icons.drive_eta;
      case "cleaner":
        return Icons.cleaning_services;
      case "mechanic":
        return Icons.build;
      default:
        return Icons.person;
    }
  }

  Future<void> _launchPhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch phone call',
        backgroundColor: Colors.grey[800],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    final String message =
        'Hello ${member['name'] ?? 'Staff'}, please confirm your check-in time: ${member['checkIn'] ?? 'N/A'}.';
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}',
    );
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch WhatsApp',
        backgroundColor: Colors.grey[800],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final name = member['name'] ?? 'N/A';
    final role = member['role'] ?? 'Staff';
    final id = member['id']?.toString() ?? 'ST000';
    final checkIn = member['checkIn'] ?? '-';
    final status = member['status'] ?? 'Present';
    final phone = member['phone'] ?? '+919876543210';

    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return InkWell(
      onTap: () {
        Get.to(() => StaffDetailsScreen(member: member));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: _getStripeColor(status),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.redAccent.withOpacity(0.15),
              backgroundImage: member['profile_photo'] != null
                  ? NetworkImage(
                      "https://test.dailyodianews.in/api/employees/${member['profile_photo']}",
                    )
                  : null,
              child: member['profile_photo'] == null
                  ? Text(
                      initial,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.redAccent,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$role | $id | Check-in: $checkIn",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.phone,
                      color: Colors.green,
                      size: 20,
                    ),
                    onPressed: () => _launchPhoneCall(phone),
                    tooltip: 'Call Staff',
                  ),
                  IconButton(
                    icon: const Icon(Icons.chat, color: Colors.blue, size: 20),
                    onPressed: () => _launchWhatsApp(phone),
                    tooltip: 'Message on WhatsApp',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
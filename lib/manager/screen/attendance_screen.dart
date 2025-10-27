import 'package:djmanager/manager/controller/attendance_controller.dart';
import 'package:djmanager/manager/screen/cameracapture_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AttendanceController controller = Get.put(AttendanceController());
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        elevation: 3,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDarkMode ? Colors.white : Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Attendance",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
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
                  'Loading attendance data...',
                  style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: isDarkMode ? Colors.grey[850] : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 6,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),
                  Obx(
                    () => controller.statusMessage.value.isNotEmpty
                        ? Text(
                            controller.statusMessage.value,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => _buildActionButton(
                      context,
                      label: "Check In",
                      icon: Icons.group,
                      isEnabled: controller.currentAttendance['check_in'] == null,
                      onTap: controller.currentAttendance['check_in'] == null
                          ? () async {
                              await Get.to(() => const CameraCaptureScreen());
                              final imageFile = controller.getCapturedImageFile();
                              if (imageFile == null) {
                                Get.snackbar(
                                  "Error",
                                  "No image captured",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              final coords = await controller.getCurrentCoordinates();
                              if (coords == null) {
                                Get.snackbar(
                                  "Error",
                                  "Could not fetch location",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              try {
                                await controller.performCheckIn(
                                  coordinates: coords,
                                  location: "Office",
                                  notes: "Check-in",
                                  image: imageFile,
                                );
                                controller.update();
                              } catch (e) {
                                Get.snackbar(
                                  "Error",
                                  "Check-in failed: $e",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Obx(
                    () => _buildActionButton(
                      context,
                      label: "Check Out",
                      icon: Icons.exit_to_app,
                      isEnabled: controller.currentAttendance['check_out'] == null,
                      onTap: controller.currentAttendance['check_out'] == null
                          ? () async {
                              await Get.to(() => const CameraCaptureScreen());
                              final imageFile = controller.getCapturedImageFile();
                              if (imageFile == null) {
                                Get.snackbar(
                                  "Error",
                                  "No image captured",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              final coords = await controller.getCurrentCoordinates();
                              if (coords == null) {
                                Get.snackbar(
                                  "Error",
                                  "Could not fetch location",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              try {
                                await controller.performCheckOut(
                                  coordinates: coords,
                                  location: "Office",
                                  notes: "Check-out",
                                  image: imageFile,
                                );
                                controller.update();
                              } catch (e) {
                                Get.snackbar(
                                  "Error",
                                  "Check-out failed: $e",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTimeSlot(context, controller.checkInTime.value, "Check In",
                              clientTime: controller.clientCheckInTime.value),
                          _buildTimeSlot(context, controller.checkOutTime.value, "Check Out",
                              clientTime: controller.clientCheckOutTime.value),
                          _buildTimeSlot(context, controller.workingHours.value, "Working Hrs"),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Obx(() {
                    if (controller.attendanceHistory.isEmpty) {
                      return Text(
                        'No attendance records found',
                        style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[700]),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Attendance History',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...controller.attendanceHistory.asMap().entries.map((entry) {
                          final record = entry.value;
                          final date =
                              DateTime.tryParse(record['date'] ?? '') != null
                                  ? DateFormat('MMM dd, yyyy').format(DateTime.parse(record['date']))
                                  : 'N/A';
                          final checkIn = record['check_in'] != null && record['check_in'].isNotEmpty
                              ? DateFormat('hh:mm a').format(DateTime.parse(record['check_in']).toLocal())
                              : 'N/A';
                          final checkOut = record['check_out'] != null && record['check_out'].isNotEmpty
                              ? DateFormat('hh:mm a').format(DateTime.parse(record['check_out']).toLocal())
                              : 'N/A';
                          final location = record['latitude'] != null && record['longitude'] != null
                              ? '(${record['latitude']}, ${record['longitude']})'
                              : 'N/A';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        date.split(' ')[1].split(',')[0],
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        date,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.access_time, size: 14, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Text('In: $checkIn',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
                                        )),
                                    const SizedBox(width: 16),
                                    Icon(Icons.logout, size: 14, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Text('Out: $checkOut',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
                                        )),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.location_on, size: 14, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Text('Location: $location',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
                                        )),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildActionButton(BuildContext context,
      {required String label,
      required IconData icon,
      bool isEnabled = true,
      VoidCallback? onTap}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isEnabled ? onTap : null,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? Colors.redAccent : Colors.grey,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSlot(BuildContext context, String time, String label,
      {DateTime? clientTime}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final displayTime = clientTime != null
        ? DateFormat('hh:mm a').format(clientTime.toLocal())
        : time;
    return Column(
      children: [
        Text(
          displayTime,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
          ),
        ),
      ],
    );
  }
}

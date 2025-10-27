import 'package:djmanager/manager/controller/attendance_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AttendanceHistoryScreen extends StatelessWidget {
  final controller = Get.find<AttendanceController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Attendance History",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
      ),
      body: Obx(() {
        if (controller.attendanceHistory.isEmpty) {
          return const Center(child: Text("No attendance records yet"));
        }

        return ListView.builder(
          itemCount: controller.attendanceHistory.length,
          itemBuilder: (context, index) {
            final record = controller.attendanceHistory[index];

            final checkInPhoto = record['photo'];
            final checkOutPhoto = record['checkout_photo'];

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Date: ${record['date'].toString().substring(0, 10)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text("Check-in: ${record['check_in'] ?? "--"}"),
                    Text("Checkout: ${record['check_out'] ?? "--"}"),
                    const SizedBox(height: 8),

                    // ✅ Show captured photos
                    Row(
                      children: [
                        if (checkInPhoto != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                // open fullscreen preview
                                Get.dialog(
                                  Dialog(
                                    child: InteractiveViewer(
                                      child: Image.network(
                                        "https://application.bhadraneemusic.com/$checkInPhoto",
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  "https://application.bhadraneemusic.com/$checkInPhoto",
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        if (checkOutPhoto != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                // open fullscreen preview
                                Get.dialog(
                                  Dialog(
                                    child: InteractiveViewer(
                                      child: Image.network(
                                        "https://application.bhadraneemusic.com/$checkOutPhoto",
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  "https://application.bhadraneemusic.com/$checkOutPhoto",
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

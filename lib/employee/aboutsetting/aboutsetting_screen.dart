import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutController extends GetxController {
  // Add any future state management logic here if needed
  final isDarkMode = false.obs; // Example state, can be tied to theme

  @override
  void onInit() {
    isDarkMode.value = Get.isDarkMode;
    super.onInit();
  }
}

class AboutSettingsScreen extends StatelessWidget {
  const AboutSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AboutController controller = Get.put(AboutController());

    return Obx(
      () => Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: controller.isDarkMode.value
                  ? [Colors.grey[900]!, Colors.black]
                  : [Colors.white, Colors.grey[200]!],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: controller.isDarkMode.value
                        ? Colors.white
                        : Colors.black87,
                  ),
                  onPressed: () => Get.back(),
                ),
                title: Text(
                  'About',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: controller.isDarkMode.value
                        ? Colors.white
                        : Colors.black87,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.redAccent.withOpacity(0.2),
                          backgroundImage: const AssetImage(
                            "assets/images/bhadra.png",
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.redAccent.withOpacity(0.3),
                                  Colors.transparent,
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              borderRadius: BorderRadius.circular(60),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "DJ Manager",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: controller.isDarkMode.value
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Version 1.0.0",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: controller.isDarkMode.value
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "DJ Manager is a complete solution to manage bookings, staff, "
                        "expenses, and events with ease. Designed for both managers and "
                        "employees to streamline workflow and improve productivity.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          height: 1.6,
                          color: controller.isDarkMode.value
                              ? Colors.grey[300]
                              : Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 25),
                      Card(
                        color: controller.isDarkMode.value
                            ? Colors.grey[850]
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.code,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Developed by",
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: controller.isDarkMode.value
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Bhadranee Music Pvt Ltd",
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: controller.isDarkMode.value
                                      ? Colors.grey[300]
                                      : Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 5),
                              GestureDetector(
                                onTap: () {
                                 
                                },
                                child: Text(
                                  "www.bhadraneemusic.com",
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.redAccent,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

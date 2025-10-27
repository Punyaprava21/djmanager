import 'package:djmanager/manager/screen/aboutus_screen.dart';
import 'package:djmanager/manager/screen/appearance_screen.dart';
import 'package:djmanager/manager/screen/changepassword_screen.dart';
import 'package:djmanager/manager/screen/editprofile_screen.dart';
import 'package:djmanager/manager/screen/helpsupport_screen.dart';
import 'package:djmanager/manager/screen/language_screen.dart';
import 'package:djmanager/manager/screen/privacy&policy_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Image.asset(
            "assets/images/bhadra.png",
            width: 34,
            height: 34,
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          "Settings",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        elevation: 0.5,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildTile(Icons.person_outline, "Edit Profile", isDark, () {
            Get.to(() => EditmyprofileScreen());
          }),
          _buildTile(Icons.lock_outline, "Change Password", isDark, () {
            Get.to(() => ChangepasswordScreen());
          }),
          _buildTile(Icons.color_lens_outlined, "Appearance", isDark, () {
            Get.to(() => AppearanceScreen());
          }),
          _buildTile(Icons.language_outlined, "Language", isDark, () {
            Get.to(() => LanguageScreen());
          }),
          _buildTile(Icons.privacy_tip_outlined, "Privacy Policy", isDark, () {
            Get.to(() => const PrivacypolicyScreen());
          }),
          _buildTile(Icons.info_outline, "About Us", isDark, () {
            Get.to(() => const AboutusScreen());
          }),
          _buildTile(Icons.help_outline, "Help & Support", isDark, () {
            Get.to(() => const HelpsupportScreen());
          }),
        ],
      ),
    );
  }

  Widget _buildTile(
    IconData icon,
    String title,
    bool isDark,
    VoidCallback onTap,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.symmetric(vertical: 5),
      elevation: 0.5,
      color: isDark ? Colors.grey[850] : Colors.white,
      child: ListTile(
        leading: Icon(icon, color: Colors.redAccent, size: 20),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ----------------- Privacy Policy Screen -----------------
class PrivacypolicyScreen extends StatelessWidget {
  const PrivacypolicyScreen({super.key});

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
          "Privacy Policy",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Privacy Policy", isDark),
              _buildPolicyCard(
                title: "Introduction",
                content:
                    "Welcome to DJ Manager. We are committed to protecting your privacy and ensuring that your personal information is handled in a safe and responsible manner. This Privacy Policy outlines how we collect, use, and protect your data.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildPolicyCard(
                title: "Data Collection",
                content:
                    "We collect personal information such as your name, email address, and phone number when you create an account or make a booking. We may also collect usage data to improve our services.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildPolicyCard(
                title: "Data Usage",
                content:
                    "Your data is used to provide and improve our services, process bookings, send notifications, and communicate with you. We do not sell your personal information to third parties.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildPolicyCard(
                title: "Data Protection",
                content:
                    "We implement industry-standard security measures to protect your data from unauthorized access, alteration, or disclosure. Your information is stored securely and accessible only to authorized personnel.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildPolicyCard(
                title: "Your Rights",
                content:
                    "You have the right to access, update, or delete your personal information. Contact us at support@djmanager.com to exercise these rights or for any privacy-related inquiries.",
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey[300] : Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildPolicyCard({
    required String title,
    required String content,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.15) : Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
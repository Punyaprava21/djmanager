import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ----------------- About Us Screen -----------------
class AboutusScreen extends StatelessWidget {
  const AboutusScreen({super.key});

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
          "About Us",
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
              _buildSectionTitle("About DJ Manager", isDark),
              _buildAboutCard(
                title: "Who We Are",
                content:
                    "DJ Manager is a leading platform designed to streamline event management and booking services for DJs and entertainers. Our goal is to connect talented professionals with clients, making event planning seamless and efficient.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildAboutCard(
                title: "Our Mission",
                content:
                    "We aim to empower DJs and event organizers by providing a user-friendly platform to manage bookings, payments, and expenses, ensuring a hassle-free experience for all users.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildAboutCard(
                title: "Our Vision",
                content:
                    "To become the go-to solution for event management, fostering creativity and reliability in the entertainment industry worldwide.",
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildAboutCard(
                title: "Contact Us",
                content:
                    "Have questions or need support? Reach out to us at support@djmanager.com or call us at +91 9876543210. We're here to help!",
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

  Widget _buildAboutCard({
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
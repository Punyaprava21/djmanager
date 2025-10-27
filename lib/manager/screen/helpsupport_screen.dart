import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpsupportScreen extends StatelessWidget {
  const HelpsupportScreen({super.key});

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
          "Help & Support",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("Get in Touch", isDark),
            _buildContactCard(
              icon: Icons.phone,
              title: "Call Support",
              description: "Speak with our support team directly.",
              actionText: "Call Now",
              onTap: () async {
                final Uri phoneUri = Uri(scheme: 'tel', path: '+919876543210');
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Unable to make a call", style: GoogleFonts.poppins())),
                  );
                }
              },
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            _buildContactCard(
              icon: Icons.email,
              title: "Email Support",
              description: "Send us an email and we'll respond within 24 hours.",
              actionText: "Send Email",
              onTap: () async {
                final Uri emailUri = Uri(
                  scheme: 'mailto',
                  path: 'support@djmanager.com',
                  query: 'subject=Support Request',
                );
                if (await canLaunchUrl(emailUri)) {
                  await launchUrl(emailUri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Unable to send email", style: GoogleFonts.poppins())),
                  );
                }
              },
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            _buildContactCard(
              icon: Icons.question_answer,
              title: "FAQs",
              description: "Find answers to common questions.",
              actionText: "View FAQs",
              onTap: () {
                // Placeholder for FAQ navigation or dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Opening FAQs", style: GoogleFonts.poppins())),
                );
              },
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            _sectionTitle("Frequently Asked Questions", isDark),
            _buildFAQSection(isDark),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, bool isDark) {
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

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String description,
    required String actionText,
    required VoidCallback onTap,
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.redAccent.withOpacity(0.1),
            child: Icon(icon, color: Colors.redAccent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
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
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(
              actionText,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection(bool isDark) {
    return Container(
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
        children: [
          _buildFAQItem(
            question: "How do I add a new booking?",
            answer: "To add a new booking, tap the 'Add Booking' button on the Bookings screen, fill in the details, and save.",
            isDark: isDark,
          ),
          _buildFAQItem(
            question: "How can I edit an existing booking?",
            answer: "Navigate to the booking details, tap the edit icon in the app bar, update the fields, and save the changes.",
            isDark: isDark,
          ),
          _buildFAQItem(
            question: "What should I do if I face a payment issue?",
            answer: "Contact our support team via phone or email, or check the payment status in the booking details.",
            isDark: isDark,
          ),
          _buildFAQItem(
            question: "How do I cancel a booking?",
            answer: "Go to the booking details, edit the status to 'Cancelled', and save the changes.",
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem({
    required String question,
    required String answer,
    required bool isDark,
  }) {
    return ExpansionTile(
      leading: Icon(
        Icons.question_answer,
        color: Colors.redAccent,
        size: 20,
      ),
      title: Text(
        question,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            answer,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ),
      ],
      backgroundColor: isDark ? Colors.grey[850] : Colors.white,
      collapsedBackgroundColor: isDark ? Colors.grey[850] : Colors.white,
      iconColor: Colors.redAccent,
      collapsedIconColor: Colors.redAccent,
    );
  }
}
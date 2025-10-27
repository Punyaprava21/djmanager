import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

/// ----------------- Language Controller -----------------
class LanguageController extends GetxController {
  var selectedLanguage = 'English'.obs;

  // Sample list of supported languages
  final List<String> languages = [
    'English',
    'Hindi',
    'Tamil',
    'Telugu',
    'Marathi',
    'Bengali',
  ];

  @override
  void onInit() {
    super.onInit();
    // Initialize with a default or saved language (e.g., from storage)
    selectedLanguage.value = 'English';
  }

  void setLanguage(String language) {
    selectedLanguage.value = language;
    // In a real app, save to storage or update app localization
    Get.snackbar(
      'Language Changed',
      'App language set to $language',
      backgroundColor: Get.isDarkMode ? Colors.grey[800] : Colors.white,
      colorText: Get.isDarkMode ? Colors.white : Colors.black87,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.language, color: Colors.redAccent),
      duration: const Duration(seconds: 2),
    );
  }
}

/// ----------------- Language Screen -----------------
class LanguageScreen extends StatelessWidget {
  final LanguageController languageController = Get.put(LanguageController());

  LanguageScreen({super.key});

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
          "Language",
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
              _sectionTitle("Select Language", isDark),
              Obx(
                () => Column(
                  children: languageController.languages.map((language) {
                    return _buildLanguageTile(
                      language: language,
                      isSelected:
                          languageController.selectedLanguage.value == language,
                      onTap: () => languageController.setLanguage(language),
                      isDark: isDark,
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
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

  Widget _buildLanguageTile({
    required String language,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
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
          border: Border.all(
            color: isSelected ? Colors.redAccent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.redAccent.withOpacity(0.1),
              child: Icon(Icons.language, color: Colors.redAccent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                language,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.redAccent, size: 24),
          ],
        ),
      ),
    );
  }
}

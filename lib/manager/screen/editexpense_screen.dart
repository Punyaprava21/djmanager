import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class EditExpenseScreen extends StatelessWidget {
  final Map<String, dynamic> expense;

  EditExpenseScreen({super.key, required this.expense});

  // Controllers for editing fields
  final expenseNameController = TextEditingController();
  final amountController = TextEditingController();
  final dateController = TextEditingController();
  final paymentModeController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Initialize controllers with expense data
    expenseNameController.text = expense['expenseName'] ?? "";
    amountController.text = (expense['amount'] ?? "").replaceAll('₹', '');
    dateController.text = expense['date'] ?? "";
    paymentModeController.text = expense['paymentMode'] ?? "";
    descriptionController.text = expense['description'] ?? "";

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
          "Edit Expense",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: false,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(isDark),
              const SizedBox(height: 16),
              _sectionTitle("Edit Expense Details", isDark),
              _buildEditForm(isDark),
              const SizedBox(height: 24),
              _buildSaveButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey[300] : Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getCategoryColor(expense['expenseName']).withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: _getCategoryColor(
              expense['expenseName'],
            ).withOpacity(0.1),
            child: Icon(
              _getCategoryIcon(expense['expenseName']),
              color: _getCategoryColor(expense['expenseName']),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expenseNameController.text,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  paymentModeController.text,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _getCategoryColor(expense['expenseName']).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "₹${amountController.text}",
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getCategoryColor(expense['expenseName']),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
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
          _buildTextField(
            controller: expenseNameController,
            label: 'Expense Name',
            icon: Icons.category,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: amountController,
            label: 'Amount',
            icon: Icons.monetization_on,
            keyboardType: TextInputType.number,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: dateController,
            label: 'Date',
            icon: Icons.date_range,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: paymentModeController,
            label: 'Payment Mode',
            icon: Icons.payment,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: descriptionController,
            label: 'Description',
            icon: Icons.description,
            maxLines: 3,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        prefixIcon: Icon(icon, color: Colors.redAccent, size: 20),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildSaveButton(bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: () {
          // Simulate saving data
          Get.back();
          Get.snackbar(
            'Expense Updated',
            'Expense details have been saved',
            backgroundColor: isDark ? Colors.grey[800] : Colors.white,
            colorText: isDark ? Colors.white : Colors.black87,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            icon: const Icon(Icons.check_circle, color: Colors.redAccent),
            duration: const Duration(seconds: 2),
          );
        },
        icon: const Icon(Icons.save, color: Colors.white, size: 22),
        label: Text(
          'Save Changes',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String? expenseName) {
    switch (expenseName) {
      case 'Fuel':
        return Icons.local_gas_station;
      case 'Driver Salary':
        return Icons.person;
      case 'Vehicle Maintenance':
        return Icons.build;
      case 'Office Rent':
        return Icons.business;
      default:
        return Icons.receipt;
    }
  }

  Color _getCategoryColor(String? expenseName) {
    switch (expenseName) {
      case 'Fuel':
        return Colors.blue;
      case 'Driver Salary':
        return Colors.green;
      case 'Vehicle Maintenance':
        return Colors.orange;
      case 'Office Rent':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

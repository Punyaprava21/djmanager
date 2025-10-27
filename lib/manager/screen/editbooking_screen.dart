import 'package:djmanager/manager/controller/editbooking_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class EditBookingScreen extends StatelessWidget {
  final Booking booking;
  final EditbookingController controller = Get.put(EditbookingController());

  EditBookingScreen({super.key, required this.booking}) {
    // Load booking data into controller fields during initialization
    controller.loadBooking(booking);
  }String to24HourFormat(TimeOfDay tod) {
  final hour = tod.hour.toString().padLeft(2, '0');
  final minute = tod.minute.toString().padLeft(2, '0');
  return '$hour:$minute:00'; // Include seconds
}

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
          "Edit Booking",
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
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Edit Customer Details", isDark),
              _buildCustomerEditCard(isDark),
              const SizedBox(height: 16),
              _sectionTitle("Edit Trip Details", isDark),
              _buildTripEditCard(isDark, context),
              const SizedBox(height: 16),
              _sectionTitle("Edit Payment Summary", isDark),
              _buildPaymentEditCard(isDark),
              const SizedBox(height: 16),
              _sectionTitle("Edit Notes", isDark),
              _buildDescriptionEditCard(isDark),
              const SizedBox(height: 24),
              _buildSaveButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- Section Title --------------------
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

  // -------------------- Customer Card --------------------
  Widget _buildCustomerEditCard(bool isDark) {
    return _buildCard(
      isDark,
      Column(
        children: [
          _buildTextField(
            controller: controller.nameController,
            label: 'Customer Name',
            icon: Icons.person,
            isDark: isDark,
            validator: (val) => val!.isEmpty ? 'Enter Customer Name' : null,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.phoneController,
            label: 'Phone',
            icon: Icons.phone,
            isDark: isDark,
            keyboardType: TextInputType.phone,
            validator: (val) => val!.isEmpty ? 'Enter Phone' : null,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.addressController,
            label: 'Address',
            icon: Icons.home,
            isDark: isDark,
            maxLines: 2,
            validator: (val) => val!.isEmpty ? 'Enter Address' : null,
          ),
        ],
      ),
    );
  }

  // -------------------- Trip Card --------------------
  Widget _buildTripEditCard(bool isDark, BuildContext context) {
    return _buildCard(
      isDark,
      Column(
        children: [
          _buildTextField(
            controller: controller.shiftController,
            label: 'Shift',
            icon: Icons.schedule,
            isDark: isDark,
            validator: (val) => val!.isEmpty ? 'Enter Shift' : null,
          ),
          const SizedBox(height: 12),
          _buildDatePicker(
            context,
            controller.dateController,
            'Date',
            Icons.calendar_today,
            isDark,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.startingPlaceController,
            label: 'Starting Place',
            icon: Icons.location_on,
            isDark: isDark,
            validator: (val) => val!.isEmpty ? 'Enter Starting Place' : null,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.endingPlaceController,
            label: 'Ending Place',
            icon: Icons.flag,
            isDark: isDark,
            validator: (val) => val!.isEmpty ? 'Enter Ending Place' : null,
          ),
          const SizedBox(height: 12),
          _buildTimePicker(
            context,
            controller.startTimeController,
            'Start Time',
            Icons.play_arrow,
            isDark,
          ),
          const SizedBox(height: 12),
          _buildTimePicker(
            context,
            controller.endTimeController,
            'End Time',
            Icons.stop,
            isDark,
          ),
        ],
      ),
    );
  }

  // -------------------- Payment Card --------------------
  Widget _buildPaymentEditCard(bool isDark) {
    return _buildCard(
      isDark,
      Column(
        children: [
          _buildTextField(
            controller: controller.fullAmountController,
            label: 'Full Amount',
            icon: Icons.money,
            isDark: isDark,
            keyboardType: TextInputType.number,
            validator: (val) => val!.isEmpty ? 'Enter Full Amount' : null,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.advanceAmountController,
            label: 'Advance Amount',
            icon: Icons.account_balance_wallet,
            isDark: isDark,
            keyboardType: TextInputType.number,
            validator: (val) => val!.isEmpty ? 'Enter Advance Amount' : null,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.pendingAmountController,
            label: 'Pending Amount',
            icon: Icons.pending_actions,
            isDark: isDark,
            keyboardType: TextInputType.number,
            enabled: false,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.paymentStatusController,
            label: 'Payment Status',
            icon: Icons.payment,
            isDark: isDark,
            validator: (val) => val!.isEmpty ? 'Enter Payment Status' : null,
          ),
        ],
      ),
    );
  }

  // -------------------- Notes Card --------------------
  Widget _buildDescriptionEditCard(bool isDark) {
    return _buildCard(
      isDark,
      _buildTextField(
        controller: controller.descriptionController,
        label: 'Description',
        icon: Icons.description,
        isDark: isDark,
        maxLines: 4,
      ),
    );
  }

  // -------------------- Save Button --------------------
  Widget _buildSaveButton(bool isDark) {
    return Obx(
      () => ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: controller.isSubmitting.value
            ? null
            : () {
                if (controller.formKey.currentState!.validate()) {
                  controller.submitUpdate(booking);
                }
              },
        icon: controller.isSubmitting.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.save, color: Colors.white, size: 22),
        label: Text(
          controller.isSubmitting.value ? 'Updating...' : 'Save Changes',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // -------------------- Reusable Widgets --------------------
  Widget _buildCard(bool isDark, Widget child) {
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
      child: child,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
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

  Widget _buildDatePicker(
    BuildContext context,
    TextEditingController controller,
    String label,
    IconData icon,
    bool isDark,
  ) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      validator: (val) => val!.isEmpty ? 'Select $label' : null,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: _inputDecoration(label, icon, isDark),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(controller.text) ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          controller.text = DateFormat('yyyy-MM-dd').format(picked);
        }
      },
    );
  }
Widget _buildTimePicker(
  BuildContext context,
  TextEditingController controller,
  String label,
  IconData icon,
  bool isDark, {
  String? Function(String?)? validator,
}) {
  return TextFormField(
    controller: controller,
    readOnly: true,
    validator: validator ?? (val) {
      if (val == null || val.isEmpty) {
        return 'Select $label';
      }
      if (!RegExp(r'^\d{2}:\d{2}:\d{2}$').hasMatch(val)) {
        return 'Invalid time format for $label';
      }
      return null;
    },
    style: GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: isDark ? Colors.white : Colors.black87,
    ),
    decoration: _inputDecoration(label, icon, isDark),
    onTap: () async {
      final initialTime = controller.text.isNotEmpty
          ? TimeOfDay.fromDateTime(
              DateFormat("HH:mm:ss").parse(controller.text),
            )
          : TimeOfDay.now();

      final picked = await showTimePicker(
        context: context,
        initialTime: initialTime,
      );

      if (picked != null) {
        // Save directly as HH:mm:ss
        final formatted =
            "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00";
        controller.text = formatted;
        print("🕒 Selected $label: $formatted");
      }
    },
  );
}

  InputDecoration _inputDecoration(String label, IconData icon, bool isDark) {
    return InputDecoration(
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

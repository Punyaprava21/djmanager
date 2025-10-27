import 'package:djmanager/manager/controller/addbooking_controller.dart';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/screen/booking_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

String formatTimeOfDay(TimeOfDay tod) {
  final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
  final minute = tod.minute.toString().padLeft(2, '0');
  final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

// Converts TimeOfDay to 24-hour format string (HH:mm) for API
String to24HourFormat(TimeOfDay tod) {
  final hour = tod.hour.toString().padLeft(2, '0');
  final minute = tod.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

class AddBookingScreen extends StatelessWidget {
  AddBookingScreen({super.key});

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _startingPlaceController = TextEditingController();
  final _endingPlaceController = TextEditingController();
  final _fullAmountController = TextEditingController();
  final _advanceAmountController = TextEditingController();
  final _descriptionController = TextEditingController();

  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);
  final Rx<TimeOfDay?> _startTime = Rx<TimeOfDay?>(null);
  final Rx<TimeOfDay?> _endTime = Rx<TimeOfDay?>(null);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final AddBookingController controller = Get.put(AddBookingController());

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        title: Text(
          'Add New Booking',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black87,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Date & Time', isDark),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildDateTimePicker(
                        context: context,
                        icon: Icons.calendar_today,
                        text: _selectedDate.value != null
                            ? '${_selectedDate.value!.day}/${_selectedDate.value!.month}/${_selectedDate.value!.year}'
                            : 'Select Date',
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (picked != null) _selectedDate.value = picked;
                        },
                        isDark: isDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildDateTimePicker(
                        context: context,
                        icon: Icons.play_arrow,
                        iconColor: Colors.redAccent,
                        text: _startTime.value != null
                            ? formatTimeOfDay(_startTime.value!)
                            : 'Start Time',
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _startTime.value ?? TimeOfDay.now(),
                          );
                          if (picked != null) {
                            _startTime.value = picked;

                            // Auto-adjust end time if it exists and is before start
                            if (_endTime.value != null) {
                              final startMinutes =
                                  picked.hour * 60 + picked.minute;
                              final endMinutes =
                                  _endTime.value!.hour * 60 +
                                  _endTime.value!.minute;
                              if (endMinutes <= startMinutes) {
                                _endTime.value = picked.replacing(
                                  hour: picked.hour + 1,
                                );
                                Get.snackbar(
                                  "Info",
                                  "End time adjusted to be after start time",
                                  backgroundColor: Colors.orange,
                                  colorText: Colors.white,
                                );
                              }
                            }
                          }
                        },
                        isDark: isDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Obx(
                      () => _buildDateTimePicker(
                        context: context,
                        icon: Icons.stop,
                        iconColor: Colors.redAccent,
                        text: _endTime.value != null
                            ? formatTimeOfDay(_endTime.value!)
                            : 'End Time',
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _endTime.value ?? TimeOfDay.now(),
                          );
                          if (picked != null) {
                            if (_startTime.value != null) {
                              final startMinutes =
                                  _startTime.value!.hour * 60 +
                                  _startTime.value!.minute;
                              final endMinutes =
                                  picked.hour * 60 + picked.minute;
                              if (endMinutes <= startMinutes) {
                                Get.snackbar(
                                  "Error",
                                  "End time must be after start time",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                            }
                            _endTime.value = picked;
                          }
                        },
                        isDark: isDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => InputDecorator(
                        decoration: InputDecoration(
                          labelText: "Shift",
                          labelStyle: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 0,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                          ),

                          // enabledBorder: OutlineInputBorder(
                          //   borderRadius: BorderRadius.circular(15),
                          //   borderSide: const BorderSide(
                          //     color: Colors.redAccent,
                          //     width: 1.5,
                          //   ),
                          // ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                              width:
                                  1, // Same as TextFormField enabledBorder width
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width:
                                  2, // Same as TextFormField focusedBorder width
                            ),
                          ),
                          filled: true,
                          fillColor: isDark
                              ? Colors.grey[800]
                              : Colors.grey[50],

                          // focusedBorder: OutlineInputBorder(
                          //   borderRadius: BorderRadius.circular(15),
                          //   borderSide: const BorderSide(
                          //     color: Colors.redAccent,
                          //     width: 1.5,
                          //   ),
                          // ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: controller.selectedShift.value.isNotEmpty
                                ? controller.selectedShift.value
                                : null,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.redAccent,
                            ),
                            hint: const Text(
                              "Select Shift",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                            items: ["day", "night"]
                                .map(
                                  (shift) => DropdownMenuItem(
                                    value: shift,
                                    child: Text(
                                      shift[0].toUpperCase() +
                                          shift.substring(1),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null)
                                controller.selectedShift.value = val;
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionTitle('Customer Details', isDark),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameController,
                label: 'Customer Name',
                icon: Icons.person,
                validator: (value) => value?.isEmpty ?? true
                    ? 'Please enter customer name'
                    : null,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _emailController,
                label: 'Email (Optional)',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null &&
                      value.isNotEmpty &&
                      !RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter phone number' : null,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _addressController,
                label: 'Address',
                icon: Icons.location_on,
                maxLines: 2,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter address' : null,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _buildSectionTitle('Trip Details', isDark),
              const SizedBox(height: 8),
              Obx(() {
                if (controller.isLoadingVehicles.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Select Vehicle",
                    labelStyle: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.redAccent,
                        width: 2,
                      ),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        width: 1, // Same as TextFormField enabledBorder width
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.redAccent,
                        width: 2, // Same as TextFormField focusedBorder width
                      ),
                    ),

                    filled: true,
                    fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Vehicle>(
                      // Fixed type from Booking to Vehicle
                      value: controller.selectedVehicle.value,
                      isExpanded: true,
                      hint: const Text(
                        "Select Vehicle",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: Colors.redAccent,
                      ),
                      items: controller.vehicles.map((v) {
                        return DropdownMenuItem(
                          value: v,
                          child: Text(
                            "${v.name} (${v.type}) - ₹${v.priceDay}/Day",
                            style: const TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          controller.selectedVehicle.value = val,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _startingPlaceController,
                label: 'Starting Place',
                icon: Icons.my_location,
                validator: (value) => value?.isEmpty ?? true
                    ? 'Please enter starting place'
                    : null,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _endingPlaceController,
                label: 'Ending Place',
                icon: Icons.location_on,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter ending place' : null,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _buildSectionTitle('Payment Details', isDark),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _fullAmountController,
                      label: 'Full Amount',
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                      validator: (value) => value?.isEmpty ?? true
                          ? 'Please enter full amount'
                          : null,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTextField(
                      controller: _advanceAmountController,
                      label: 'Advance Amount',
                      icon: Icons.payment,
                      keyboardType: TextInputType.number,
                      validator: (value) => value?.isEmpty ?? true
                          ? 'Please enter advance amount'
                          : null,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _descriptionController,
                label: 'Description (Optional)',
                icon: Icons.description,
                maxLines: 2,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _buildSaveButton(isDark, controller),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    required bool isDark,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          fontSize: 12,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
        prefixIcon: Icon(icon, color: Colors.redAccent, size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      style: GoogleFonts.poppins(
        fontSize: 12,
        color: isDark ? Colors.white : Colors.black87,
      ),
    );
  }

  Widget _buildDateTimePicker({
    required BuildContext context,
    required IconData icon,
    Color? iconColor,
    required String text,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? Colors.redAccent, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: text.contains('Select') || text.contains('Time')
                      ? isDark
                            ? Colors.grey[400]
                            : Colors.grey[600]
                      : isDark
                      ? Colors.white
                      : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(bool isDark, AddBookingController controller) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            if (_selectedDate.value == null ||
                _startTime.value == null ||
                _endTime.value == null ||
                controller.selectedVehicle.value == null ||
                controller.selectedShift.value.isEmpty) {
              Get.snackbar(
                'Error',
                'Please fill all required fields',
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }

            final formattedDate =
                "${_selectedDate.value!.year}-${_selectedDate.value!.month.toString().padLeft(2, '0')}-${_selectedDate.value!.day.toString().padLeft(2, '0')}";
            final fullAmount =
                double.tryParse(_fullAmountController.text) ?? 0.0;
            final advanceAmount =
                double.tryParse(_advanceAmountController.text) ?? 0.0;
            final pendingAmount = fullAmount - advanceAmount;

            final success = await controller.addBooking(
              vehicleId: controller.selectedVehicle.value!.id,
              date: formattedDate,
              shift: controller.selectedShift.value,
              name: _nameController.text.trim(),
              email: _emailController.text.trim().isEmpty
                  ? null
                  : _emailController.text.trim(),
              contactNo: _phoneController.text.trim(),
              address: _addressController.text.trim(),
              startingPlace: _startingPlaceController.text.trim(),
              endingPlace: _endingPlaceController.text.trim(),
              startTime: to24HourFormat(_startTime.value!),
              endTime: to24HourFormat(_endTime.value!),
              fullAmount: fullAmount,
              advanceAmount: advanceAmount,
              pendingAmount: pendingAmount,
              description: _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
              status: 'pending',
              paymentStatus: advanceAmount > 0 ? 'partial' : 'pending',
              paymentMethod: 'cash',
            );

            if (success) {
              // Clear form
              _nameController.clear();
              _emailController.clear();
              _phoneController.clear();
              _addressController.clear();
              _startingPlaceController.clear();
              _endingPlaceController.clear();
              _fullAmountController.clear();
              _advanceAmountController.clear();
              _descriptionController.clear();
              _selectedDate.value = null;
              _startTime.value = null;
              _endTime.value = null;
              controller.selectedVehicle.value = null;
              controller.selectedShift.value = 'day';

              Get.off(() => BookingScreen());
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: const Icon(Icons.add, color: Colors.white, size: 20),
        label: Text(
          'Add Booking',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

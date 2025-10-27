import 'package:djmanager/manager/controller/addexpense_controller.dart';
import 'package:djmanager/manager/controller/expense_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AddExpenseScreen extends StatelessWidget {
  final AddExpenseController controller = Get.put(AddExpenseController());
  final ExpensesController expensesController = Get.put(ExpensesController());
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Add Expense',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        ),
        backgroundColor: isDarkMode
            ? (theme.appBarTheme.backgroundColor ?? Colors.grey[850])
            : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 18),

              /// ----------------- Date Selection -----------------
              Obx(
                () => GestureDetector(
                  onTap: () => controller.selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: Colors.redAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            controller.selectedDate.value != null
                                ? DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(controller.selectedDate.value!)
                                : 'Select Date',
                            style: TextStyle(
                              fontSize: 14,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              /// ----------------- Expense Name -----------------
              _buildTextField(
                theme: theme,
                controller: controller.expenseNameController,
                label: 'Expense Name',
                icon: Icons.description,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter expense name' : null,
              ),
              const SizedBox(height: 20),

              /// ----------------- Amount -----------------
              _buildTextField(
                theme: theme,
                controller: controller.amountController,
                label: 'Amount',
                icon: Icons.currency_rupee,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter amount';
                  final parsed = double.tryParse(value!);
                  if (parsed == null) return 'Enter a valid number';
                  if (parsed <= 0) return 'Amount must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              /// ----------------- Note -----------------
              _buildTextField(
                theme: theme,
                controller: controller.noteController,
                label: 'Note (Optional)',
                icon: Icons.note_alt_outlined,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 20),

              /// ----------------- Payment Mode -----------------
              Obx(
                () => DropdownButtonFormField<String>(
                  value: controller.selectedPaymentMode.value,
                  decoration: InputDecoration(
                    labelText: 'Payment Mode',
                    labelStyle: const TextStyle(fontSize: 14),
                    prefixIcon: const Icon(
                      Icons.payment,
                      color: Colors.redAccent,
                      size: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                  ),
                  items: controller.paymentModes.map((String mode) {
                    return DropdownMenuItem<String>(
                      value: mode,
                      child: Text(mode),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      controller.selectedPaymentMode.value = value,
                  validator: (value) =>
                      value == null ? 'Please select payment mode' : null,
                ),
              ),
              const SizedBox(height: 40),

              /// ----------------- Submit Button -----------------
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.submitExpense,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Add Expense',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ----------------- Reusable Text Field -----------------
  Widget _buildTextField({
    required ThemeData theme,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.redAccent, size: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
    );
  }
}

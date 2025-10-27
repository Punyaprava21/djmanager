import 'package:djmanager/manager/controller/expense_controller.dart';
import 'package:djmanager/manager/screen/expense_screen.dart';
import 'package:djmanager/manager/services/expenseservice/addexpense_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:djmanager/manager/models/expense_model.dart';

class AddExpenseController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final amountController = TextEditingController();
  final expenseNameController = TextEditingController();
  final noteController = TextEditingController();

  var selectedDate = Rxn<DateTime>();
  var selectedPaymentMode = Rxn<String>();
  var isLoading = false.obs;

  final paymentModes = const ['cash', 'card', 'bank_transfer', 'upi'];

  final AddExpenseService _expenseService = AddExpenseService();

  /// Pick a date
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      selectedDate.value = picked;
      debugPrint('📅 Date selected: $picked');
    }
  }

  /// Submit expense
  Future<void> submitExpense() async {
    final theme = Get.context!.theme;

    if (!formKey.currentState!.validate() ||
        selectedDate.value == null ||
        selectedPaymentMode.value == null) {
      Get.snackbar(
        'Error',
        'Please fill all required fields',
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
      return;
    }

    isLoading.value = true;

    try {
      final formattedDate = selectedDate.value!.toIso8601String();

      debugPrint(
        '📤 Submitting expense -> '
        'name=${expenseNameController.text.trim()}, '
        'amount=${amountController.text.trim()}, '
        'date=$formattedDate, '
        'paymentMode=${selectedPaymentMode.value}, '
        'note=${noteController.text.trim()}',
      );

      // Call API
      final Expense expense = await _expenseService.addExpense(
        date: formattedDate,
        expenseName: expenseNameController.text.trim(),
        amount: double.parse(amountController.text.trim()),
        paymentMode: selectedPaymentMode.value!,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      );

      debugPrint('📥 API Response: ${expense.toJson()}');

      Get.snackbar(
        'Success',
        'Expense "${expense.expenseName}" added successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );

      // Clear form
      expenseNameController.clear();
      amountController.clear();
      noteController.clear();
      selectedDate.value = null;
      selectedPaymentMode.value = null;

      // ✅ Automatically redirect to ExpensesScreen
      final expensesController = Get.find<ExpensesController>();
      expensesController.addNewExpense(expense); // Add to list
      Get.offAll(
        () => ExpenseScreen(),
      ); // Redirect and remove AddExpenseScreen from stack
    } catch (e) {
      debugPrint('❌ Expense submission failed: $e');
      String errorMessage = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Error',
        errorMessage,
        backgroundColor: theme.colorScheme.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 5),
        mainButton: TextButton(
          onPressed: submitExpense,
          child: const Text('Retry', style: TextStyle(color: Colors.white)),
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    expenseNameController.dispose();
    noteController.dispose();
    super.onClose();
  }
}

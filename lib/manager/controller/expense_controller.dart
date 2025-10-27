import 'package:djmanager/manager/services/expenseservice/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:djmanager/manager/models/expense_model.dart';

class ExpensesController extends GetxController {
  final ExpenseService _service = ExpenseService();

  var expenses = <Expense>[].obs;
  var filteredExpenses = <Expense>[].obs;

  var selectedFilter = 'All'.obs;
  var selectedDateFilter = 'All'.obs;

  Rx<DateTimeRange?> selectedDateRange = Rx<DateTimeRange?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchExpenses(); // initial load
  }

  /// Change custom date range
  void changeCustomDateRange(DateTime start, DateTime end) async {
    selectedDateRange.value = DateTimeRange(start: start, end: end);
    await fetchExpensesByDate(start, end);
  }

  /// Fetch expenses by custom date range
  Future<void> fetchExpensesByDate(DateTime start, DateTime end) async {
    try {
      final data = await _service.fetchDateexpense(
        startDate: start,
        endDate: end,
      );
      expenses.value = data.map((e) => Expense.fromJson(e)).toList();
      applyPaymentModeFilter();
    } catch (e) {
      print("❌ Error fetching expenses by date: $e");
      expenses.clear();
      filteredExpenses.clear();
    }
  }

  /// Fetch expenses based on selected date filter
  Future<void> fetchExpenses({String? dateFilter}) async {
    try {
      List<Map<String, dynamic>> data = [];

      switch (dateFilter ?? selectedDateFilter.value) {
        case 'Today':
          data = await _service.fetchTodayexpense();
          break;
        case 'This Month':
          data = await _service.fetchMonthexpense();
          break;
        case 'Last Month':
          // You can implement fetchLastMonthExpense() in service
          data = await _service.fetchAllExpenses();
          break;
        case 'All':
        default:
          data = await _service.fetchAllExpenses();
          break;
      }

      expenses.value = data.map((e) => Expense.fromJson(e)).toList();
      applyPaymentModeFilter();
    } catch (e) {
      print("❌ Error fetching expenses: $e");
      expenses.clear();
      filteredExpenses.clear();
    }
  }

  /// Filter by payment mode
  void applyPaymentModeFilter() {
    if (selectedFilter.value == 'All') {
      filteredExpenses.value = List.from(expenses);
    } else {
      filteredExpenses.value = expenses
          .where(
            (e) =>
                e.paymentMode?.toLowerCase() ==
                selectedFilter.value.toLowerCase(),
          )
          .toList();
    }
  }

  /// Change payment mode filter
  void changePaymentFilter(String filter) {
    selectedFilter.value = filter;
    applyPaymentModeFilter();
  }

  /// Change date filter
  void changeDateFilter(String filter) {
    selectedDateFilter.value = filter;
    selectedDateRange.value = null;
    fetchExpenses(dateFilter: filter);
  }

  /// Add a new expense
  void addNewExpense(Expense expense) {
    expenses.add(expense);
    applyPaymentModeFilter();
  }
}

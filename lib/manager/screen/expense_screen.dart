import 'package:djmanager/manager/controller/expense_controller.dart';
import 'package:djmanager/manager/screen/addexpense_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:djmanager/manager/models/expense_model.dart';

class ExpenseScreen extends StatelessWidget {
  ExpenseScreen({super.key});

  final ExpensesController controller = Get.put(ExpensesController());

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Expenses",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.fetchExpenses,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Row with horizontal scrolling
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _statCard(
                          "Total",
                          controller.expenses.length.toString(),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _statCard(
                          "Cash",
                          controller.expenses
                              .where(
                                (e) => e.paymentMode.toLowerCase() == 'cash',
                              )
                              .length
                              .toString(),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _statCard(
                          "UPI",
                          controller.expenses
                              .where(
                                (e) => e.paymentMode.toLowerCase() == 'upi',
                              )
                              .length
                              .toString(),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _statCard(
                          "Card",
                          controller.expenses
                              .where(
                                (e) => e.paymentMode.toLowerCase() == 'card',
                              )
                              .length
                              .toString(),
                          isDark,
                        ),
                        const SizedBox(width: 8),
                        _statCard(
                          "Bank Transfer",
                          controller.expenses
                              .where(
                                (e) =>
                                    e.paymentMode.toLowerCase() ==
                                    'bank_transfer',
                              )
                              .length
                              .toString(),
                          isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Filters Row
                  // Filters Row
                  // Filters Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterButton(
                          "All",
                          controller.selectedFilter.value == 'All',
                          isDark,
                          () => controller.changePaymentFilter('All'),
                        ),
                        const SizedBox(width: 8),
                        _filterButton(
                          "Cash",
                          controller.selectedFilter.value == 'Cash',
                          isDark,
                          () => controller.changePaymentFilter('Cash'),
                        ),
                        const SizedBox(width: 8),
                        _filterButton(
                          "UPI",
                          controller.selectedFilter.value == 'UPI',
                          isDark,
                          () => controller.changePaymentFilter('UPI'),
                        ),
                        const SizedBox(width: 8),
                        _filterButton(
                          "Card",
                          controller.selectedFilter.value == 'Card',
                          isDark,
                          () => controller.changePaymentFilter('Card'),
                        ),
                        const SizedBox(width: 8),
                        _filterButton(
                          "Bank Transfer",
                          controller.selectedFilter.value == 'Bank Transfer',
                          isDark,
                          () => controller.changePaymentFilter('Bank Transfer'),
                        ),
                        const SizedBox(width: 16),

                        // Predefined date filter
                        DropdownButton<String>(
                          value: controller.selectedDateFilter.value,
                          items: ['All', 'Today', 'This Month', 'Last Month']
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) controller.changeDateFilter(val);
                          },
                        ),

                        const SizedBox(width: 12),

                        // Custom date picker button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final picked = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(2023),
                              lastDate: DateTime.now(),
                              initialDateRange:
                                  controller.selectedDateRange.value,
                            );

                            if (picked != null) {
                              controller.changeCustomDateRange(
                                picked.start,
                                picked.end,
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.date_range,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            "Select Date",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Expense List
                  if (controller.filteredExpenses.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          "No expenses to display",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: controller.filteredExpenses
                          .map((expense) => ExpenseCard(expense: expense))
                          .toList(),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.add),
        label: Text(
          "Add Expense",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        onPressed: () async {
          // Navigate to AddExpenseScreen and wait for new expense
          final Expense? newExpense = await Get.to(() => AddExpenseScreen());
          if (newExpense != null) {
            controller.addNewExpense(newExpense);
          }
        },
      ),
    );
  }

  Widget _statCard(String title, String value, bool isDark) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _filterButton(
    String text,
    bool isSelected,
    bool isDark,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.redAccent
              : (isDark ? Colors.grey[850] : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Colors.redAccent
                : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
            width: 1,
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}

/// ----------------- Expense Card -----------------
// ----------------- ExpenseCard -----------------
class ExpenseCard extends StatelessWidget {
  final Expense expense;

  const ExpenseCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color stripeColor;
    IconData icon;
    switch (expense.expenseName?.toLowerCase()) {
      case "fuel":
        stripeColor = Colors.blueAccent;
        icon = Icons.local_gas_station;
        break;
      case "driver salary":
        stripeColor = Colors.green;
        icon = Icons.person;
        break;
      case "vehicle maintenance":
        stripeColor = Colors.orange;
        icon = Icons.build;
        break;
      case "office rent":
        stripeColor = Colors.purple;
        icon = Icons.home_work;
        break;
      default:
        stripeColor = Colors.teal;
        icon = Icons.receipt_long;
    }

    final date = expense.date != null
        ? DateTime.parse(expense.date!).toLocal().toString().split(' ')[0]
        : 'N/A';

    return InkWell(
      onTap: () => Get.to(() => ExpenseDetailScreen(expense: expense)),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: stripeColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.redAccent.withOpacity(0.15),
              child: Icon(icon, color: Colors.redAccent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.expenseName ?? 'Expense',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$date · ${expense.paymentMode ?? 'N/A'}",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  if (expense.note != null && expense.note!.isNotEmpty)
                    Text(
                      expense.note!,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                '₹${expense.amount ?? 0}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------- ExpenseDetailScreen -----------------
class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Expense Details",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        // actions: [
        //   IconButton(
        //     onPressed: () {
        //       Get.to(() => EditExpenseScreen(expense: expense));
        //     },
        //     icon: Icon(Icons.edit, color: Colors.redAccent),
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerCard(isDark),
            const SizedBox(height: 16),
            _infoCard(isDark),
            const SizedBox(height: 16),
            _descriptionCard(isDark),
          ],
        ),
      ),
      // bottomNavigationBar: Padding(
      //   padding: const EdgeInsets.all(16),
      //   child: ElevatedButton(
      //     style: ElevatedButton.styleFrom(
      //       backgroundColor: Colors.redAccent,
      //       padding: const EdgeInsets.symmetric(vertical: 12),
      //       shape: RoundedRectangleBorder(
      //         borderRadius: BorderRadius.circular(12),
      //       ),
      //     ),
      //     onPressed: () {
      //       Get.snackbar(
      //         "Receipt",
      //         "Opening receipt for ${expense.expenseName ?? 'N/A'}",
      //         backgroundColor: isDark ? Colors.grey[800] : Colors.white,
      //         colorText: isDark ? Colors.white : Colors.black87,
      //       );
      //     },
      //     child: Text(
      //       "View Invoice",
      //       style: GoogleFonts.poppins(
      //         fontWeight: FontWeight.w600,
      //         fontSize: 15,
      //         color: Colors.white,
      //       ),
      //     ),
      //   ),
      // ),
    );
  }

  Widget _headerCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getCategoryColor(expense.expenseName).withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: _getCategoryColor(
              expense.expenseName,
            ).withOpacity(0.1),
            child: Icon(
              _getCategoryIcon(expense.expenseName),
              color: _getCategoryColor(expense.expenseName),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.expenseName ?? 'Unknown Expense',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  expense.paymentMode ?? 'N/A',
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
              color: _getCategoryColor(expense.expenseName).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '₹${expense.amount ?? 0}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getCategoryColor(expense.expenseName),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String? name) {
    switch (name) {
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

  Color _getCategoryColor(String? name) {
    switch (name) {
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

  Widget _infoCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _detailRow(
            Icons.category,
            "Category",
            expense.expenseName ?? 'N/A',
            isDark,
          ),
          _divider(),
          _detailRow(
            Icons.payment,
            "Payment Mode",
            expense.paymentMode ?? 'N/A',
            isDark,
          ),
          _divider(),
          _detailRow(
            Icons.monetization_on,
            "Amount",
            '₹${expense.amount}',
            isDark,
            valueColor: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _descriptionCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Description",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            expense.note ?? "No description provided",
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String title,
    String value,
    bool isDark, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDark ? Colors.grey[400] : Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(height: 1, thickness: 0.5, color: Colors.grey[300]);
  }
}

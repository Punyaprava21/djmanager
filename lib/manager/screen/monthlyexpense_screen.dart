import 'package:flutter/material.dart';
class MonthlyexpenseScreen extends StatelessWidget {
  const MonthlyexpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Sample expense data
    final expenses = [
      {'item': 'Equipment Rental', 'amount': '₹5,000', 'date': 'Oct 1, 2025'},
      {'item': 'Travel Costs', 'amount': '₹4,500', 'date': 'Oct 5, 2025'},
      {'item': 'Staff Wages', 'amount': '₹3,000', 'date': 'Oct 10, 2025'},
    ];

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Monthly Expenses',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          final expense = expenses[index];
          return Card(
            color: isDarkMode ? Colors.grey[850] : Colors.white,
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: Icon(Icons.receipt, color: Colors.red[600], size: 24),
              title: Text(
                expense['item']!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.white : Colors.grey[800],
                ),
              ),
              subtitle: Text(
                '${expense['amount']} • ${expense['date']}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';

class PendingAmountScreen extends StatelessWidget {
  const PendingAmountScreen({
    super.key,
    required List<Map<String, String>> pendingAmountData,
  });

  void _navigateToFilterPage(BuildContext context) {}

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Sample pending amount data
    final pendingPayments = [
      {
        'event': 'Wedding Party',
        'customerName': 'John Doe',
        'fullAmount': '₹20,000',
        'advanceAmount': '₹5,000',
        'pendingAmount': '₹15,000',
        'receivedAmount': '₹5,000',
        'dueDate': 'Oct 10, 2025',
      },
      {
        'event': 'Club Night',
        'customerName': 'Jane Smith',
        'fullAmount': '₹15,000',
        'advanceAmount': '₹3,000',
        'pendingAmount': '₹12,000',
        'receivedAmount': '₹3,000',
        'dueDate': 'Oct 12, 2025',
      },
      {
        'event': 'Private Event',
        'customerName': 'Alice Brown',
        'fullAmount': '₹25,000',
        'advanceAmount': '₹10,000',
        'pendingAmount': '₹15,000',
        'receivedAmount': '₹10,000',
        'dueDate': 'Oct 15, 2025',
      },
    ];

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Pending Amount',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 18,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _navigateToFilterPage(context),
            tooltip: 'Filter by Date',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pendingPayments.length,
        itemBuilder: (context, index) {
          final payment = pendingPayments[index];
          return Card(
            color: isDarkMode ? Colors.grey[850] : Colors.white,
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: Icon(Icons.payment, color: Colors.orange[600], size: 24),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      payment['event']!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDarkMode ? Colors.white : Colors.grey[800],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'Pending: ${payment['pendingAmount']}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
              subtitle: Text(
                'Due: ${payment['dueDate']}',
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

class Expense {
  final int id;
  final String date;
  final String expenseName;
  final double amount;
  final String paymentMode;
  final String? note;

  Expense({
    required this.id,
    required this.date,
    required this.expenseName,
    required this.amount,
    required this.paymentMode,
    this.note,
  });

  /// ✅ Factory constructor for JSON deserialization
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: _parseInt(json['id']),
      date: json['date']?.toString() ?? '',
      expenseName: json['expense_name']?.toString() ?? '',
      amount: _parseDouble(json['amount']),
      paymentMode: json['payment_mode']?.toString() ?? '',
      note: json['note']?.toString(),
    );
  }

  /// ✅ Convert object back to JSON
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "date": date,
      "expense_name": expenseName,
      "amount": amount,
      "payment_mode": paymentMode,
      "note": note,
    };
  }

  /// ----------------- Helpers -----------------
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}

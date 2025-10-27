import 'dart:convert';
import 'package:djmanager/manager/models/expense_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class AddExpenseService {
 
  Future<Expense> addExpense({
    required String date,
    required String expenseName,
    required double amount,
    required String paymentMode,
    String? note,
  }) async {
    final token = await TokenHelper.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Token not found. Please login again.");
    }

    final url = Uri.parse("$baseUrl/expenses");

    final body = {
      "date": date, 
      "expense_name": expenseName, 
      "amount": amount,
      "payment_mode": paymentMode,
      "note": note ?? "",
    };

    final response = await http.post(
      url,
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    final decoded = jsonDecode(response.body);
    print("📝 AddExpense response: $decoded");

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded['expense'] != null) {
        return Expense.fromJson(decoded['expense']);
      } else {
        throw Exception("Expense data not found in response");
      }
    } else {
      String message = "Failed to add expense";
      if (decoded is Map && decoded.containsKey('message')) {
        message = decoded['message'].toString();
      }
      throw Exception(message);
    }
  }
}

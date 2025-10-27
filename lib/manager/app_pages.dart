import 'package:djmanager/auth/login_screen.dart';
import 'package:djmanager/manager/bindings/expense_binding.dart';
import 'package:djmanager/manager/bindings/login_binding.dart';
import 'package:djmanager/manager/screen/addexpense_screen.dart';
import 'package:djmanager/manager/screen/booking_screen.dart';
import 'package:djmanager/manager/screen/dashboard_screen.dart';
import 'package:djmanager/manager/screen/main_screen.dart';
import 'package:get/get.dart';

class AppPages {
  final args = Get.arguments as Map<String, dynamic>?;
  static final pages = [
    GetPage(
      name: '/login',
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: '/main',
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return MainScreen(
          username: args?['username'] ?? 'DJ User',
          profilePhotoUrl: args?['profilePhotoUrl'] ?? '',
        );
      },
    ),
    GetPage(
      name: '/dashboard',
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return ManagerDashboardView(
          username: args?['username'] ?? 'DJ User',
          profilePhotoUrl: args?['profilePhotoUrl'] ?? '',
        );
      },
    ),
    GetPage(
      name: '/booking',
      page: () {
        return BookingScreen();
      },
    ),
    GetPage(
      name: '/add-expense',
      page: () => AddExpenseScreen(),
      binding: ExpenseBinding(),
    ),
  ];
}

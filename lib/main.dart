// import 'package:djmanager/screen/login_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       title: 'Manager App',
//       themeMode: ThemeMode.system,
//       theme: ThemeData(
//         useMaterial3: true, // Enable Material 3
//         colorScheme: ColorScheme.fromSwatch(
//           primarySwatch: Colors.blue,
//           brightness: Brightness.light,
//           backgroundColor: Colors.white,
//         ),
//         fontFamily: 'Roboto',
//         scaffoldBackgroundColor: Colors.white,
//         appBarTheme: AppBarTheme(
//           backgroundColor: Colors.blue,
//           foregroundColor: Colors.white,
//         ),
//         textTheme: TextTheme(
//           titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//           bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
//           bodyMedium: TextStyle(fontSize: 14, color: Colors.black54),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.blue,
//             foregroundColor: Colors.white,
//           ),
//         ),
//       ),
//       darkTheme: ThemeData(
//         useMaterial3: true, // Enable Material 3
//         colorScheme: ColorScheme.fromSwatch(
//           primarySwatch: Colors.blue,
//           brightness: Brightness.dark,
//           backgroundColor: Colors.grey[900],
//         ),
//         fontFamily: 'Roboto',
//         scaffoldBackgroundColor: Colors.grey[900],
//         appBarTheme: AppBarTheme(
//           backgroundColor: Colors.grey[850],
//           foregroundColor: Colors.white,
//         ),
//         textTheme: TextTheme(
//           titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//           bodyLarge: TextStyle(fontSize: 16, color: Colors.white),
//           bodyMedium: TextStyle(fontSize: 14, color: Colors.white70),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.blueGrey,
//             foregroundColor: Colors.white,
//           ),
//         ),
//       ),
//       home: LoginScreen(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }




import 'package:djmanager/auth/login_screen.dart';
import 'package:djmanager/manager/screen/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'manager/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); // ✅ Initialize storage
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = GetStorage();

    // ✅ Check login status
    final bool isLoggedIn = storage.read('isLoggedIn') ?? false;
    final String username = storage.read('username') ?? '';
    final String profilePhotoUrl = storage.read('profilePhotoUrl') ?? '';

    return GetMaterialApp(
      title: 'Manager App',
      debugShowCheckedModeBanner: false,

      themeMode: ThemeMode.system,

      // ✅ Light Theme
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      // ✅ Dark Theme
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      // ✅ If already logged in → MainScreen, else → LoginScreen
      home: isLoggedIn
          ? MainScreen(username: username, profilePhotoUrl: profilePhotoUrl)
          : const LoginScreen(),

      getPages: AppPages.pages,
    );
  }
}

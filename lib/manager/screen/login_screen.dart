// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controller/login_controller.dart';

// class LoginScreen extends StatelessWidget {
//   const LoginScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final LoginController controller = Get.find<LoginController>();
//     final isDarkMode =
//         MediaQuery.of(context).platformBrightness == Brightness.dark;

//     final themeData = isDarkMode
//         ? ThemeData(
//             brightness: Brightness.dark,
//             scaffoldBackgroundColor: Colors.black87,
//             inputDecorationTheme: InputDecorationTheme(
//               hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
//               filled: true,
//               fillColor: Colors.grey[900],
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               prefixIconColor: Colors.redAccent,
//             ),
//             elevatedButtonTheme: ElevatedButtonThemeData(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.redAccent,
//                 padding: EdgeInsets.symmetric(vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           )
//         : ThemeData(
//             brightness: Brightness.light,
//             scaffoldBackgroundColor: Colors.grey[50],
//             inputDecorationTheme: InputDecorationTheme(
//               hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
//               filled: true,
//               fillColor: Colors.grey[200],
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               prefixIconColor: Colors.redAccent,
//             ),
//             elevatedButtonTheme: ElevatedButtonThemeData(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.redAccent,
//                 padding: EdgeInsets.symmetric(vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           );

//     return Theme(
//       data: themeData,
//       child: Scaffold(
//         body: SafeArea(
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 24.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Icon(
//                   Icons.music_note_rounded,
//                   size: 80,
//                   color: Colors.redAccent,
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'DJ Manager',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 29,
//                     fontWeight: FontWeight.bold,
//                     letterSpacing: 1.5,
//                     fontFamily: 'Montserrat',
//                   ),
//                 ),
//                 SizedBox(height: 48),

//                 TextFormField(
//                   controller: controller.emailController,
//                   decoration: InputDecoration(
//                     hintText: 'Email',
//                     prefixIcon: Icon(Icons.email, size: 20),
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                 ),

//                 SizedBox(height: 16),

//                 TextFormField(
//                   controller: controller.passwordController,
//                   decoration: InputDecoration(
//                     hintText: 'Password',
//                     prefixIcon: Icon(Icons.lock, size: 20),
//                   ),
//                   obscureText: true,
//                 ),

//                 SizedBox(height: 24),

//                 ElevatedButton(
//                   onPressed: controller.login,
//                   child: Text(
//                     'Log In',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

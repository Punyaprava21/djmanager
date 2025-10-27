// import 'dart:convert';
// import 'package:djmanager/manager/models/booking_model.dart';
// import 'package:djmanager/manager/models/vehicle_model.dart';
// import 'package:djmanager/manager/services/token_helper.dart';
// import 'package:djmanager/manager/utility/constant.dart';
// import 'package:http/http.dart' as http;

// class AddBookingService {

//   /// Fetch vehicles (implement based on your API; example below)
//   Future<List<Vehicle>> fetchVehicles() async {
//     try {
//       final token = await TokenHelper.getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('Token not found. Please login again.');
//       }

//       final url = Uri.parse('$baseUrl/vehicles');
//       final response = await http.get(
//         url,
//         headers: {
//           "Accept": "application/json",
//           "Authorization": "Bearer $token",
//         },
//       );

//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final data = jsonDecode(response.body);
//         if (data['success'] == true && data['data'] != null) {
//           return (data['data'] as List)
//               .map((v) => Vehicle.fromJson(v))
//               .toList();
//         } else {
//           throw Exception(data['message'] ?? 'Failed to fetch vehicles');
//         }
//       } else {
//         throw Exception('Failed to fetch vehicles: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching vehicles: $e');
//     }
//   }

//   /// Add a new booking
//   Future<Booking> addBooking({
//     required int vehicleId,
//     required String date,
//     required String shift,
//     required String name,
//     required String? email, // Optional
//     required String contactNo,
//     required String address,
//     required String startingPlace,
//     required String endingPlace,
//     required String startTime,
//     required String endTime,
//     required double fullAmount,
//     required double advanceAmount,
//     required double pendingAmount,
//     String? description,
//     String status = "pending",
//     required String paymentStatus, // Now required, passed from controller
//     String paymentMethod = "cash",
//   }) async {
//     try {
//       final token = await TokenHelper.getToken();
//       if (token == null || token.isEmpty) {
//         throw Exception('Token not found. Please login again.');
//       }

//       final url = Uri.parse('$baseUrl/bookings');

//       final body = {
//         "vehicle_id": vehicleId,
//         "date": date,
//         "shift": shift,
//         "name": name,
//         "email": email ?? "",
//         "contact_no": contactNo,
//         "address": address,
//         "starting_place": startingPlace,
//         "ending_place": endingPlace,
//         "start_time": startTime,
//         "end_time": endTime,
//         "full_amount": fullAmount,
//         "advance_amount": advanceAmount,
//         "pending_amount": pendingAmount,
//         "description": description ?? "",
//         "status": status,
//         "payment_status": paymentStatus, // Dynamic from controller
//         "payment_method": paymentMethod,
//       };

//       print("📡 POST $url");
//       print("📤 Request body: $body");

//       final response = await http.post(
//         url,
//         headers: {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//           "Authorization": "Bearer $token",
//         },
//         body: jsonEncode(body),
//       );

//       print("📥 Response [${response.statusCode}]: ${response.body}");
//       final data = jsonDecode(response.body);

//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         if (data['success'] == true && data['data']?['booking'] != null) {
//           return Booking.fromJson(data['data']['booking']);
//         } else {
//           throw Exception(data['message'] ?? "API returned invalid response");
//         }
//       } else {
//         final message =
//             data['message'] ?? 'Failed to add booking (${response.statusCode})';
//         throw Exception(message);
//       }
//     } catch (e) {
//       print("❌ Error adding booking: $e");
//       throw Exception('Error adding booking: $e');
//     }
//   }
// }

// /// ✅ Fetch vehicles
// Future<List<Vehicle>> fetchVehicles() async {
//   try {
//     final token = await TokenHelper.getToken(); // check if needed
//     final url = Uri.parse(" _baseUrl/vehicles");

//     print("📡 GET $url");

//     final response = await http.get(
//       url,
//       headers: {
//         "Accept": "application/json",
//         if (token != null && token.isNotEmpty)
//           "Authorization": "Bearer $token", // add only if needed
//       },
//     );

//     print("📥 Vehicles Response [${response.statusCode}]: ${response.body}");
//     final data = jsonDecode(response.body);

//     if (response.statusCode == 200 && data['success'] == true) {
//       List vehicles = data['data'];
//       return vehicles.map((e) => Vehicle.fromJson(e)).toList();
//     } else {
//       final message = data['message'] ?? 'Failed to load vehicles';
//       throw Exception(message);
//     }
//   } catch (e) {
//     print("❌ Error fetching vehicles: $e");
//     throw Exception("Error fetching vehicles: $e");
//   }
// }




import 'dart:convert';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class AddBookingService {
  /// Fetch vehicles
  Future<List<Vehicle>> fetchVehicles() async {
    try {
      final token = await TokenHelper.getToken();
      final url = Uri.parse("$baseUrl/vehicles");

      print("📡 GET $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          if (token != null && token.isNotEmpty)
            "Authorization": "Bearer $token",
        },
      );

      print("📥 Vehicles Response [${response.statusCode}]: ${response.body}");
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        List vehicles = data['data'];
        return vehicles.map((e) => Vehicle.fromJson(e)).toList();
      } else {
        final message = data['message'] ?? 'Failed to load vehicles';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error fetching vehicles: $e");
      throw Exception("Error fetching vehicles: $e");
    }
  }

  /// Add a new booking
  Future<Booking?> addBooking({
    required int vehicleId,
    required String date,
    required String shift,
    required String name,
    required String? email,
    required String contactNo,
    required String address,
    required String startingPlace,
    required String endingPlace,
    required String startTime,
    required String endTime,
    required double fullAmount,
    required double advanceAmount,
    required double pendingAmount,
    String? description,
    String status = "pending",
    required String paymentStatus,
    String paymentMethod = "cash",
  }) async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token not found. Please login again.');
      }

      final url = Uri.parse('$baseUrl/bookings');
      final body = {
        "vehicle_id": vehicleId,
        "date": date,
        "shift": shift,
        "name": name,
        "email": email ?? "",
        "contact_no": contactNo,
        "address": address,
        "starting_place": startingPlace,
        "ending_place": endingPlace,
        "start_time": startTime,
        "end_time": endTime,
        "full_amount": fullAmount,
        "advance_amount": advanceAmount,
        "pending_amount": pendingAmount,
        "description": description ?? "",
        "status": status,
        "payment_status": paymentStatus,
        "payment_method": paymentMethod,
      };

      print("📡 POST $url");
      print("📤 Request body: $body");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      print("📥 Response [${response.statusCode}]: ${response.body}");
      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (data['success'] == true && data['data']?['booking'] != null) {
          try {
            final booking = Booking.fromJson(data['data']['booking']);
            print("✅ Parsed Booking: ID ${booking.id}");
            return booking;
          } catch (e) {
            print("❌ Error parsing Booking: $e");
            throw Exception('Failed to parse booking data: $e');
          }
        } else {
          print(
            "❌ Invalid response: success=${data['success']}, data.booking=${data['data']?['booking']}",
          );
          throw Exception(data['message'] ?? "API returned invalid response");
        }
      } else {
        print("❌ Server error: ${response.statusCode}");
        final message =
            data['message'] ?? 'Failed to add booking (${response.statusCode})';
        throw Exception(message);
      }
    } catch (e) {
      print("❌ Error adding booking: $e");
      throw Exception('Error adding booking: $e');
    }
  }
}

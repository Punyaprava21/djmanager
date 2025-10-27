import 'dart:convert';
import 'package:djmanager/manager/models/booking_model.dart';
import 'package:djmanager/manager/services/token_helper.dart';
import 'package:djmanager/manager/utility/constant.dart';
import 'package:http/http.dart' as http;

class AllbookingService {
  /// Fetch all bookings from the API
  Future<List<Booking>> fetchBookings() async {
    try {
      final token = await TokenHelper.getToken(); // get token
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings");
      print("📡 GET $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token", // always pass token
        },
      );

      print("📥 Full Response [${response.statusCode}]: ${response.body}");
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> bookingsData = data['data'] is List
              ? data['data'] as List<dynamic>
              : (data['data']['bookings'] ?? []) as List<dynamic>;
          final List<Booking> bookings = bookingsData
              .whereType<Map<String, dynamic>>()
              .map((e) => Booking.fromJson(e))
              .toList();
          if (bookings.isEmpty) {
            print("⚠️ No valid booking data found in response");
          }
          return bookings;
        } else {
          throw Exception(data['message'] ?? 'Failed to load bookings');
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        throw Exception(
          "Failed to fetch bookings. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("❌ Error fetching bookings: $e");
      throw Exception("Error fetching bookings: $e");
    }
  }

  Future<List<Booking>> fetchfilterday() async {
    try {
      final token = await TokenHelper.getToken(); // get token
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings?shift=day");
      print("📡 GET $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("📥 Full Response [${response.statusCode}]: ${response.body}");
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> bookingsData = data['data'] is List
              ? data['data'] as List<dynamic>
              : (data['data']['bookings'] ?? []) as List<dynamic>;
          final List<Booking> bookings = bookingsData
              .whereType<Map<String, dynamic>>()
              .map((e) => Booking.fromJson(e))
              .toList();
          if (bookings.isEmpty) {
            print("⚠️ No valid booking data found in response");
          }
          return bookings;
        } else {
          throw Exception(data['message'] ?? 'Failed to load bookings');
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        throw Exception(
          "Failed to fetch bookings. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("❌ Error fetching bookings: $e");
      throw Exception("Error fetching bookings: $e");
    }
  }

  Future<List<Booking>> fetchfilternight() async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings?shift=night");
      print("📡 GET $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token", // always pass token
        },
      );

      print("📥 Full Response [${response.statusCode}]: ${response.body}");
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> bookingsData = data['data'] is List
              ? data['data'] as List<dynamic>
              : (data['data']['bookings'] ?? []) as List<dynamic>;
          final List<Booking> bookings = bookingsData
              .whereType<Map<String, dynamic>>()
              .map((e) => Booking.fromJson(e))
              .toList();
          if (bookings.isEmpty) {
            print("⚠️ No valid booking data found in response");
          }
          return bookings;
        } else {
          throw Exception(data['message'] ?? 'Failed to load bookings');
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        throw Exception(
          "Failed to fetch bookings. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("❌ Error fetching bookings: $e");
      throw Exception("Error fetching bookings: $e");
    }
  }

  Future<List<Booking>> fetchfiltername({String? name}) async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings?customer_name=name");
      print("📡 GET $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token", // always pass token
        },
      );

      print("📥 Full Response [${response.statusCode}]: ${response.body}");
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> bookingsData = data['data'] is List
              ? data['data'] as List<dynamic>
              : (data['data']['bookings'] ?? []) as List<dynamic>;
          final List<Booking> bookings = bookingsData
              .whereType<Map<String, dynamic>>()
              .map((e) => Booking.fromJson(e))
              .toList();
          if (bookings.isEmpty) {
            print("⚠️ No valid booking data found in response");
          }
          return bookings;
        } else {
          throw Exception(data['message'] ?? 'Failed to load bookings');
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        throw Exception(
          "Failed to fetch bookings. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("❌ Error fetching bookings: $e");
      throw Exception("Error fetching bookings: $e");
    }
  }

  Future<List<Booking>> fetchfiltertoday() async {
    try {
      final token = await TokenHelper.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("Authorization token is missing");
      }

      final url = Uri.parse("$baseUrl/bookings?day=today");
      print("📡 GET $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token", // always pass token
        },
      );

      print("📥 Full Response [${response.statusCode}]: ${response.body}");
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> bookingsData = data['data'] is List
              ? data['data'] as List<dynamic>
              : (data['data']['bookings'] ?? []) as List<dynamic>;
          final List<Booking> bookings = bookingsData
              .whereType<Map<String, dynamic>>()
              .map((e) => Booking.fromJson(e))
              .toList();
          if (bookings.isEmpty) {
            print("⚠️ No valid booking data found in response");
          }
          return bookings;
        } else {
          throw Exception(data['message'] ?? 'Failed to load bookings');
        }
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized: Invalid token or session expired");
      } else {
        throw Exception(
          "Failed to fetch bookings. Status code: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("❌ Error fetching bookings: $e");
      throw Exception("Error fetching bookings: $e");
    }
  }
}

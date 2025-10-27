// import 'package:intl/intl.dart';

// class Booking {
//   final int id;
//   final int vehicleId;
//   final int? customerId;
//   final String date;
//   final String shift;
//   final String startingPlace;
//   final String endingPlace;
//   final String startTime;
//   final String endTime;
//   final double fullAmount;
//   final double advanceAmount;
//   final double pendingAmount;
//   final String? description;
//   final String status;
//   final String paymentStatus;
//   final int createdBy;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//   final Vehicle? vehicle;
//   final Customer? customer;
//   final Invoice? invoice;
//   final List<Transaction>? transactions;
//   final String name;
//   final String? email;
//   final String contactNo;
//   final String address;

//   Booking({
//     required this.id,
//     required this.vehicleId,
//     this.customerId,
//     required this.date,
//     required this.shift,
//     required this.startingPlace,
//     required this.endingPlace,
//     required this.startTime,
//     required this.endTime,
//     required this.fullAmount,
//     required this.advanceAmount,
//     required this.pendingAmount,
//     this.description,
//     required this.status,
//     required this.paymentStatus,
//     required this.createdBy,
//     required this.createdAt,
//     required this.updatedAt,
//     this.vehicle,
//     this.customer,
//     this.invoice,
//     this.transactions,
//     required this.name,
//     this.email,
//     required this.contactNo,
//     required this.address,
//   });

//   factory Booking.fromJson(Map<String, dynamic> json) {
//     int parseInt(dynamic value) {
//       if (value == null) return 0;
//       if (value is int) return value;
//       if (value is String) return int.tryParse(value) ?? 0;
//       print(
//         "⚠️ parseInt: Invalid value for int: $value (type: ${value.runtimeType})",
//       );
//       return 0;
//     }

//     double parseDouble(dynamic value) {
//       if (value == null) return 0.0;
//       if (value is num) return value.toDouble();
//       if (value is String) return double.tryParse(value) ?? 0.0;
//       print(
//         "⚠️ parseDouble: Invalid value for double: $value (type: ${value.runtimeType})",
//       );
//       return 0.0;
//     }

//     String normalizeTime(dynamic value) {
//       if (value == null) return '';
//       final raw = value.toString().trim();
//       if (raw.isEmpty) return '';

//       try {
//         DateTime dt;

//         if (raw.contains('AM') || raw.contains('PM')) {
//           // e.g. "09:00 AM"
//           dt = DateFormat.jm().parse(raw);
//         } else if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(raw)) {
//           // e.g. "09:00"
//           dt = DateFormat("HH:mm").parse(raw);
//         } else if (RegExp(r'^\d{1,2}:\d{2}:\d{2}$').hasMatch(raw)) {
//           // already correct format
//           return raw;
//         } else {
//           // fallback
//           dt = DateTime.parse("1970-01-01 $raw");
//         }

//         return DateFormat("HH:mm:ss").format(dt); // ✅ correct API format
//       } catch (e) {
//         print("⚠ normalizeTime failed for '$raw': $e");
//         return raw;
//       }
//     }

//     try {
//       return Booking(
//         id: parseInt(json['id']),
//         vehicleId: parseInt(json['vehicle_id']),
//         customerId: json['customer_id'] != null
//             ? parseInt(json['customer_id'])
//             : null,
//         date: json['date']?.toString() ?? '',
//         shift: json['shift']?.toString() ?? '',
//         startingPlace: json['starting_place']?.toString() ?? '',
//         endingPlace: json['ending_place']?.toString() ?? '',
//         startTime: normalizeTime(json['start_time']),
//         endTime: normalizeTime(json['end_time']),
//         fullAmount: parseDouble(json['full_amount']),
//         advanceAmount: parseDouble(json['advance_amount']),
//         pendingAmount: parseDouble(json['pending_amount']),
//         description: json['description']?.toString(),
//         status: json['status']?.toString() ?? '',
//         paymentStatus: json['payment_status']?.toString() ?? '',
//         createdBy: parseInt(json['created_by']),
//         createdAt:
//             DateTime.tryParse(json['created_at']?.toString() ?? '') ??
//             DateTime.now(),
//         updatedAt:
//             DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
//             DateTime.now(),
//         vehicle:
//             json['vehicle'] != null && json['vehicle'] is Map<String, dynamic>
//             ? Vehicle.fromJson(json['vehicle'] as Map<String, dynamic>)
//             : null,
//         customer:
//             json['customer'] != null && json['customer'] is Map<String, dynamic>
//             ? Customer.fromJson(json['customer'] as Map<String, dynamic>)
//             : null,
//         invoice:
//             json['invoice'] != null && json['invoice'] is Map<String, dynamic>
//             ? Invoice.fromJson(json['invoice'] as Map<String, dynamic>)
//             : null,
//         transactions:
//             (json['transactions'] != null && json['transactions'] is List)
//             ? (json['transactions'] as List)
//                   .whereType<Map<String, dynamic>>()
//                   .map((t) => Transaction.fromJson(t))
//                   .toList()
//             : null,
//         name:
//             json['name']?.toString() ??
//             (json['customer'] != null &&
//                     json['customer'] is Map<String, dynamic>
//                 ? json['customer']['name']?.toString() ?? ''
//                 : ''),
//         email: json['email']?.toString(),
//         contactNo:
//             json['contact_no']?.toString() ??
//             (json['customer'] != null &&
//                     json['customer'] is Map<String, dynamic>
//                 ? json['customer']['contact_no']?.toString() ?? ''
//                 : ''),
//         address:
//             json['address']?.toString() ??
//             (json['customer'] != null &&
//                     json['customer'] is Map<String, dynamic>
//                 ? json['customer']['address']?.toString() ?? ''
//                 : ''),
//       );
//     } catch (e) {
//       print("❌ Error in Booking.fromJson: $e (JSON: $json)");
//       rethrow;
//     }
//   }
// }

// // vehicle_model.dart
// class Vehicle {
//   final int id;
//   final String name;
//   final String type;
//   final String priceDay;
//   final String priceNight;

//   Vehicle({
//     required this.id,
//     required this.name,
//     required this.type,
//     required this.priceDay,
//     required this.priceNight,
//   });

//   factory Vehicle.fromJson(Map<String, dynamic> json) {
//     int parseInt(dynamic v) {
//       if (v == null) return 0;
//       if (v is int) return v;
//       if (v is String) return int.tryParse(v) ?? 0;
//       return 0;
//     }

//     return Vehicle(
//       id: parseInt(json['id']),
//       name: json['name']?.toString() ?? '',
//       type: json['type']?.toString() ?? '',
//       priceDay: json['price_day']?.toString() ?? '',
//       priceNight: json['price_night']?.toString() ?? '',
//     );
//   }
// }

// // customer_model.dart
// class Customer {
//   final int id;
//   final String name;
//   final String? email;
//   final String contactNo;
//   final String address;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   Customer({
//     required this.id,
//     required this.name,
//     this.email,
//     required this.contactNo,
//     required this.address,
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   factory Customer.fromJson(Map<String, dynamic> json) {
//     try {
//       return Customer(
//         name: json['name'] as String,
//         email: json['email'] as String?,

//         id: int.tryParse(json['id'].toString()) ?? 0,
//         contactNo: json['contact_no']?.toString() ?? '',
//         address: json['address']?.toString() ?? '',

//         createdAt:
//             DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
//         updatedAt:
//             DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
//       );
//     } catch (e) {
//       print("❌ Error in Customer.fromJson: $e");
//       rethrow;
//     }
//   }
// }

// // invoice_model.dart
// class Invoice {
//   final int id;
//   final String invoiceNo;
//   final int bookingId;
//   final String issueDate;
//   final String status;
//   final int createdBy;
//   final DateTime? deletedAt;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   Invoice({
//     required this.id,
//     required this.invoiceNo,
//     required this.bookingId,
//     required this.issueDate,
//     required this.status,
//     required this.createdBy,
//     this.deletedAt,
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   factory Invoice.fromJson(Map<String, dynamic> json) {
//     try {
//       return Invoice(
//         invoiceNo: json['invoice_no'] as String,

//         issueDate: json['issue_date'] as String,
//         status: json['status'] as String,

//         id: int.tryParse(json['id'].toString()) ?? 0,
//         bookingId: int.tryParse(json['booking_id'].toString()) ?? 0,
//         createdBy: int.tryParse(json['created_by'].toString()) ?? 0,
//         deletedAt: json['deleted_at'] != null
//             ? DateTime.tryParse(json['deleted_at'])
//             : null,
//         createdAt:
//             DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
//         updatedAt:
//             DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
//       );
//     } catch (e) {
//       print("❌ Error in Invoice.fromJson: $e");
//       rethrow;
//     }
//   }
// }

// // transaction_model.dart
// class Transaction {
//   final int id;
//   final String transactionNo;
//   final int bookingId;
//   final int? invoiceId;
//   final String amount;
//   final String paymentMethod;
//   final String type;
//   final int createdBy;
//   final DateTime? deletedAt;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   Transaction({
//     required this.id,
//     required this.transactionNo,
//     required this.bookingId,
//     this.invoiceId,
//     required this.amount,
//     required this.paymentMethod,
//     required this.type,
//     required this.createdBy,
//     this.deletedAt,
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   factory Transaction.fromJson(Map<String, dynamic> json) {
//     try {
//       return Transaction(
//         transactionNo: json['transaction_no'] as String,

//         amount: json['amount'] as String,
//         paymentMethod: json['payment_method'] as String,
//         type: json['type'] as String,

//         id: int.tryParse(json['id'].toString()) ?? 0,
//         bookingId: int.tryParse(json['booking_id'].toString()) ?? 0,
//         invoiceId: json['invoice_id'] != null
//             ? int.tryParse(json['invoice_id'].toString())
//             : null,
//         createdBy: int.tryParse(json['created_by'].toString()) ?? 0,
//         deletedAt: json['deleted_at'] != null
//             ? DateTime.tryParse(json['deleted_at'])
//             : null,
//         createdAt:
//             DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
//         updatedAt:
//             DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
//       );
//     } catch (e) {
//       print("❌ Error in Transaction.fromJson: $e");
//       rethrow;
//     }
//   }
// }


import 'package:intl/intl.dart';

class Booking {
  final int id;
  final int vehicleId;
  final int? customerId;
  final String date;
  final String shift;
  final String startingPlace;
  final String endingPlace;
  final String startTime;
  final String endTime;
  final double fullAmount;
  final double advanceAmount;
  final double pendingAmount;
  final String? description;
  final String status;
  final String paymentStatus;
  final int createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Vehicle? vehicle;
  final Customer? customer;
  final Invoice? invoice;
  final List<Transaction>? transactions;
  final String name;
  final String? email;
  final String contactNo;
  final String address;

  Booking({
    required this.id,
    required this.vehicleId,
    this.customerId,
    required this.date,
    required this.shift,
    required this.startingPlace,
    required this.endingPlace,
    required this.startTime,
    required this.endTime,
    required this.fullAmount,
    required this.advanceAmount,
    required this.pendingAmount,
    this.description,
    required this.status,
    required this.paymentStatus,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.vehicle,
    this.customer,
    this.invoice,
    this.transactions,
    required this.name,
    this.email,
    required this.contactNo,
    required this.address,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      print(
        "⚠️ parseInt: Invalid value for int: $value (type: ${value.runtimeType})",
      );
      return 0;
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      print(
        "⚠️ parseDouble: Invalid value for double: $value (type: ${value.runtimeType})",
      );
      return 0.0;
    }

    String normalizeTime(dynamic value) {
      if (value == null) return '';
      final raw = value.toString().trim();
      if (raw.isEmpty) return '';

      try {
        DateTime dt;

        if (raw.contains('AM') || raw.contains('PM')) {
          // e.g. "09:00 AM"
          dt = DateFormat.jm().parse(raw);
        } else if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(raw)) {
          // e.g. "09:00"
          dt = DateFormat("HH:mm").parse(raw);
        } else if (RegExp(r'^\d{1,2}:\d{2}:\d{2}$').hasMatch(raw)) {
          // already correct format
          return raw;
        } else {
          // fallback
          dt = DateTime.parse("1970-01-01 $raw");
        }

        return DateFormat("HH:mm:ss").format(dt); // ✅ correct API format
      } catch (e) {
        print("⚠ normalizeTime failed for '$raw': $e");
        return raw;
      }
    }

    try {
      return Booking(
        id: parseInt(json['id']),
        vehicleId: parseInt(json['vehicle_id']),
        customerId: json['customer_id'] != null
            ? parseInt(json['customer_id'])
            : null,
        date: json['date']?.toString() ?? '',
        shift: json['shift']?.toString() ?? '',
        startingPlace: json['starting_place']?.toString() ?? '',
        endingPlace: json['ending_place']?.toString() ?? '',
        startTime: normalizeTime(json['start_time']),
        endTime: normalizeTime(json['end_time']),
        fullAmount: parseDouble(json['full_amount']),
        advanceAmount: parseDouble(json['advance_amount']),
        pendingAmount: parseDouble(json['pending_amount']),
        description: json['description']?.toString(),
        status: json['status']?.toString() ?? '',
        paymentStatus: json['payment_status']?.toString() ?? '',
        createdBy: parseInt(json['created_by']),
        createdAt:
            DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
            DateTime.now(),
        vehicle:
            json['vehicle'] != null && json['vehicle'] is Map<String, dynamic>
            ? Vehicle.fromJson(json['vehicle'] as Map<String, dynamic>)
            : null,
        customer:
            json['customer'] != null && json['customer'] is Map<String, dynamic>
            ? Customer.fromJson(json['customer'] as Map<String, dynamic>)
            : null,
        invoice:
            json['invoice'] != null && json['invoice'] is Map<String, dynamic>
            ? Invoice.fromJson(json['invoice'] as Map<String, dynamic>)
            : null,
        transactions:
            (json['transactions'] != null && json['transactions'] is List)
            ? (json['transactions'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map((t) => Transaction.fromJson(t))
                  .toList()
            : null,
        name:
            json['name']?.toString() ??
            (json['customer'] != null &&
                    json['customer'] is Map<String, dynamic>
                ? json['customer']['name']?.toString() ?? 'Unknown'
                : 'Unknown'),
        email: json['email']?.toString(),
        contactNo:
            json['contact_no']?.toString() ??
            (json['customer'] != null &&
                    json['customer'] is Map<String, dynamic>
                ? json['customer']['contact_no']?.toString() ?? 'N/A'
                : 'N/A'),
        address:
            json['address']?.toString() ??
            (json['customer'] != null &&
                    json['customer'] is Map<String, dynamic>
                ? json['customer']['address']?.toString() ?? 'N/A'
                : 'N/A'),
      );
    } catch (e) {
      print("❌ Error in Booking.fromJson: $e (JSON: $json)");
      rethrow;
    }
  }

  Booking copyWith({
    int? id,
    int? vehicleId,
    int? customerId,
    String? date,
    String? shift,
    String? startingPlace,
    String? endingPlace,
    String? startTime,
    String? endTime,
    double? fullAmount,
    double? advanceAmount,
    double? pendingAmount,
    String? description,
    String? status,
    String? paymentStatus,
    int? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    Vehicle? vehicle,
    Customer? customer,
    Invoice? invoice,
    List<Transaction>? transactions,
    String? name,
    String? email,
    String? contactNo,
    String? address,
  }) {
    return Booking(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      customerId: customerId ?? this.customerId,
      date: date ?? this.date,
      shift: shift ?? this.shift,
      startingPlace: startingPlace ?? this.startingPlace,
      endingPlace: endingPlace ?? this.endingPlace,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      fullAmount: fullAmount ?? this.fullAmount,
      advanceAmount: advanceAmount ?? this.advanceAmount,
      pendingAmount: pendingAmount ?? this.pendingAmount,
      description: description ?? this.description,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      vehicle: vehicle ?? this.vehicle,
      customer: customer ?? this.customer,
      invoice: invoice ?? this.invoice,
      transactions: transactions ?? this.transactions,
      name: name ?? this.name,
      email: email ?? this.email,
      contactNo: contactNo ?? this.contactNo,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'customer_id': customerId,
      'date': date,
      'shift': shift,
      'starting_place': startingPlace,
      'ending_place': endingPlace,
      'start_time': startTime,
      'end_time': endTime,
      'full_amount': fullAmount,
      'advance_amount': advanceAmount,
      'pending_amount': pendingAmount,
      'description': description,
      'status': status,
      'payment_status': paymentStatus,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'vehicle': vehicle?.toJson(),
      'customer': customer?.toJson(),
      'invoice': invoice?.toJson(),
      'transactions': transactions?.map((t) => t.toJson()).toList(),
      'name': name,
      'email': email,
      'contact_no': contactNo,
      'address': address,
    };
  }
}

class Vehicle {
  final int id;
  final String name;
  final String type;
  final String priceDay;
  final String priceNight;

  Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.priceDay,
    required this.priceNight,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return Vehicle(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      priceDay: json['price_day']?.toString() ?? '',
      priceNight: json['price_night']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'price_day': priceDay,
      'price_night': priceNight,
    };
  }
}

class Customer {
  final int id;
  final String name;
  final String? email;
  final String contactNo;
  final String address;
  final DateTime createdAt;
  final DateTime updatedAt;

  Customer({
    required this.id,
    required this.name,
    this.email,
    required this.contactNo,
    required this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    try {
      return Customer(
        id: int.tryParse(json['id'].toString()) ?? 0,
        name: json['name']?.toString() ?? 'Unknown',
        email: json['email']?.toString(),
        contactNo: json['contact_no']?.toString() ?? 'N/A',
        address: json['address']?.toString() ?? 'N/A',
        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      );
    } catch (e) {
      print("❌ Error in Customer.fromJson: $e");
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'contact_no': contactNo,
      'address': address,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class Invoice {
  final int id;
  final String invoiceNo;
  final int bookingId;
  final String issueDate;
  final String status;
  final int createdBy;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Invoice({
    required this.id,
    required this.invoiceNo,
    required this.bookingId,
    required this.issueDate,
    required this.status,
    required this.createdBy,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    try {
      return Invoice(
        id: int.tryParse(json['id'].toString()) ?? 0,
        invoiceNo: json['invoice_no']?.toString() ?? '',
        bookingId: int.tryParse(json['booking_id'].toString()) ?? 0,
        issueDate: json['issue_date']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        createdBy: int.tryParse(json['created_by'].toString()) ?? 0,
        deletedAt: json['deleted_at'] != null
            ? DateTime.tryParse(json['deleted_at'])
            : null,
        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      );
    } catch (e) {
      print("❌ Error in Invoice.fromJson: $e");
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_no': invoiceNo,
      'booking_id': bookingId,
      'issue_date': issueDate,
      'status': status,
      'created_by': createdBy,
      'deleted_at': deletedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class Transaction {
  final int id;
  final String transactionNo;
  final int bookingId;
  final int? invoiceId;
  final String amount;
  final String paymentMethod;
  final String type;
  final int createdBy;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    required this.id,
    required this.transactionNo,
    required this.bookingId,
    this.invoiceId,
    required this.amount,
    required this.paymentMethod,
    required this.type,
    required this.createdBy,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    try {
      return Transaction(
        id: int.tryParse(json['id'].toString()) ?? 0,
        transactionNo: json['transaction_no']?.toString() ?? '',
        bookingId: int.tryParse(json['booking_id'].toString()) ?? 0,
        invoiceId: json['invoice_id'] != null
            ? int.tryParse(json['invoice_id'].toString())
            : null,
        amount: json['amount']?.toString() ?? '0.0',
        paymentMethod: json['payment_method']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        createdBy: int.tryParse(json['created_by'].toString()) ?? 0,
        deletedAt: json['deleted_at'] != null
            ? DateTime.tryParse(json['deleted_at'])
            : null,
        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      );
    } catch (e) {
      print("❌ Error in Transaction.fromJson: $e");
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_no': transactionNo,
      'booking_id': bookingId,
      'invoice_id': invoiceId,
      'amount': amount,
      'payment_method': paymentMethod,
      'type': type,
      'created_by': createdBy,
      'deleted_at': deletedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
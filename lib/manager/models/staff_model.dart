import 'dart:io';

class StaffRequest {
  String name;
  String email;
  String password;
  String passwordConfirmation;
  String phoneNo;
  String dob; // Format: YYYY-MM-DD
  String gender;
  String address;
  String city;
  String state;
  String pincode;
  String idProofType;
  String idProofNo;
  String designation;
  double salary;
  File? profilePhoto;

  StaffRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.phoneNo,
    required this.dob,
    required this.gender,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.idProofType,
    required this.idProofNo,
    required this.designation,
    required this.salary,
    this.profilePhoto,
  });

  /// Convert model to JSON for API request (excluding File)
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      "password": password,
      "password_confirmation": passwordConfirmation,
      "phone_no": phoneNo,
      "dob": dob,
      "gender": gender,
      "address": address,
      "city": city,
      "state": state,
      "pincode": pincode,
      "id_proof_type": idProofType,
      "id_proof_no": idProofNo,
      "designation": designation,
      "salary": salary,
      // profile_photo will be sent separately as MultipartFile
    };
  }

  /// Factory constructor to create StaffRequest from JSON (optional)
  factory StaffRequest.fromJson(Map<String, dynamic> json) {
    return StaffRequest(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      passwordConfirmation: json['password_confirmation'] ?? '',
      phoneNo: json['phone_no'] ?? '',
      dob: json['dob'] ?? '',
      gender: json['gender'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      idProofType: json['id_proof_type'] ?? '',
      idProofNo: json['id_proof_no'] ?? '',
      designation: json['designation'] ?? '',
      salary: (json['salary'] != null)
          ? double.tryParse(json['salary'].toString()) ?? 0.0
          : 0.0,
      profilePhoto: null,
    );
  }
}

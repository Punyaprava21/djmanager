class Employee {
  final int id;
  final String name;
  final String email;
  final String? phoneNo;
  final String? dob;
  final String? gender;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? designation;
  final int? salary;
  final String? idProofType;
  final String? idProofNo;
  final String? profilePhoto;
  final String? createdAt;
  final String? updatedAt;

  Employee({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNo,
    this.dob,
    this.gender,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.designation,
    this.salary,
    this.idProofType,
    this.idProofNo,
    this.profilePhoto,
    this.createdAt,
    this.updatedAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    // Normalize gender to match dropdown options
    String? normalizedGender = json['gender']?.toString();
    if (normalizedGender != null) {
      const genderOptions = ['Male', 'Female', 'Other'];
      normalizedGender = genderOptions.firstWhere(
        (option) => option.toLowerCase() == normalizedGender?.toLowerCase(),
        orElse: () => normalizedGender!,
      );
    }

    return Employee(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phoneNo: json['phone'],
      dob: json['dob'],
      gender: normalizedGender,
      address: json['address'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      designation: json['designation'],
      salary: json['salary'] != null ? int.tryParse(json['salary'].toString()) : null,
      idProofType: json['id_proof_type'],
      idProofNo: json['id_proof_no'],
      profilePhoto: json['profile_photo'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phoneNo,
      'dob': dob,
      'gender': gender,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'designation': designation,
      'salary': salary,
      'id_proof_type': idProofType,
      'id_proof_no': idProofNo,
      'profile_photo': profilePhoto,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
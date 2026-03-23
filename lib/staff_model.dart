class Staff {
  final String staffId;
  final String firstName;
  final String lastName;
  final String gender;
  final String dob;
  final String hireDate;
  final String email;
  final String phone;
  final String address;
  final String emergencyContact;
  final String role;
  final String securityClearance;
  final String shiftPreference;
  final bool hasAdminAccess;
  final bool hasMedicalTraining;

  Staff({
    required this.staffId,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.dob,
    required this.hireDate,
    required this.email,
    required this.phone,
    required this.address,
    required this.emergencyContact,
    required this.role,
    required this.securityClearance,
    required this.shiftPreference,
    required this.hasAdminAccess,
    required this.hasMedicalTraining,
  });

  Staff copyWith({
    String? staffId,
    String? firstName,
    String? lastName,
    String? gender,
    String? dob,
    String? hireDate,
    String? email,
    String? phone,
    String? address,
    String? emergencyContact,
    String? role,
    String? securityClearance,
    String? shiftPreference,
    bool? hasAdminAccess,
    bool? hasMedicalTraining,
  }) {
    return Staff(
      staffId: staffId ?? this.staffId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      hireDate: hireDate ?? this.hireDate,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      role: role ?? this.role,
      securityClearance: securityClearance ?? this.securityClearance,
      shiftPreference: shiftPreference ?? this.shiftPreference,
      hasAdminAccess: hasAdminAccess ?? this.hasAdminAccess,
      hasMedicalTraining: hasMedicalTraining ?? this.hasMedicalTraining,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staffId': staffId,
      'firstName': firstName,
      'lastName': lastName,
      'gender': gender,
      'dob': dob,
      'hireDate': hireDate,
      'email': email,
      'phone': phone,
      'address': address,
      'emergencyContact': emergencyContact,
      'role': role,
      'securityClearance': securityClearance,
      'shiftPreference': shiftPreference,
      'hasAdminAccess': hasAdminAccess,
      'hasMedicalTraining': hasMedicalTraining,
    };
  }
}

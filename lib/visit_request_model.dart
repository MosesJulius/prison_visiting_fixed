class VisitRequest {
  final String firstName;
  final String lastName;
  final String idNumber;
  final String email;
  final String phone;
  final String relationship;
  final String inmateId;
  final String inmateName;
  final String visitDate;
  final String timeOfDay;
  final String visitType;
  final String purpose;
  final bool agreedToTerms;

  VisitRequest({
    required this.firstName,
    required this.lastName,
    required this.idNumber,
    required this.email,
    required this.phone,
    required this.relationship,
    required this.inmateId,
    required this.inmateName,
    required this.visitDate,
    required this.timeOfDay,
    required this.visitType,
    required this.purpose,
    required this.agreedToTerms,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'idNumber': idNumber,
      'email': email,
      'phone': phone,
      'relationship': relationship,
      'inmateId': inmateId,
      'inmateName': inmateName,
      'visitDate': visitDate,
      'timeOfDay': timeOfDay,
      'visitType': visitType,
      'purpose': purpose,
      'agreedToTerms': agreedToTerms,
    };
  }
}

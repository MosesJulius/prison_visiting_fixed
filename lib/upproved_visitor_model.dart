class Visitor {
  final int id;
  final String visitorId;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String fullName;

  Visitor({
    required this.id,
    required this.visitorId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
  }) : fullName = '$firstName $lastName';

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['id'] ?? 0,
      visitorId: json['visitorId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phone: json['phoneNumber'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'visitorId': visitorId,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phone,
      'email': email,
    };
  }
}

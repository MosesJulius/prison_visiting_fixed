class RegisteredVisitor {
  final int id;
  final String? fullName;
  final String? email;
  final String? password;

  RegisteredVisitor({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
  });

  factory RegisteredVisitor.fromJson(Map<String, dynamic> json) {
    return RegisteredVisitor(
      id: json['id'],
      fullName: json['fullName'],
      email: json['email'],
      password: json['password'],
    );
  }

  get contactNumber => null;
}

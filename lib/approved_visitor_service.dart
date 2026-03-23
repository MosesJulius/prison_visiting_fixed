import 'dart:convert';
import 'upproved_visitor_model.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';

class VisitorService {
  static const String baseUrl = 'http://localhost:8080/api/v1/approvedVisitor';

  Future<List<Visitor>> getApprovedVisitors() async {
    try {
      final response = await AuthService.authenticatedRequest(
        '$baseUrl/getting',
        method: 'GEzT',
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Visitor.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to load approved visitors: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching approved visitors: $e');
    }
  }

  Future<bool> addApprovedVisitor(Visitor visitor) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '$baseUrl/adding',
        method: 'POST',
        body: {
          'firstName': visitor.firstName,
          'lastName': visitor.lastName,
          'phoneNumber': visitor.phone,
          'email': visitor.email,
          'visitorId': visitor.visitorId,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error adding approved visitor: $e');
    }
  }

  Future<bool> sendSmsNotification(String phoneNumber, String message) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '$baseUrl/send-sms',
        method: 'POST',
        body: {'phoneNumber': phoneNumber, 'message': message},
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error sending SMS: $e');
    }
  }
}

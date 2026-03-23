import 'staff_model.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class ApiService {
  static String get _baseUrl => ApiConfig.baseUrl;

  static Future<bool> addStaff(Staff staff) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '$_baseUrl/staff/staff/adding',
        method: 'POST',
        body: staff.toJson(),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to add staff: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to add staff: $e');
    }
  }
}

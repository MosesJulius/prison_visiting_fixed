import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:prison_visiting_fixed/register_visitor.dart';

class RegisteredVisitorService {
  static const String _baseUrl =
      'http://localhost:8080/api/v1/register/register/getting';

  static Future<List<RegisteredVisitor>> getAllRegisteredVisitors() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse
          .map((visitor) => RegisteredVisitor.fromJson(visitor))
          .toList();
    } else {
      throw Exception('Failed to load registered visitors');
    }
  }
}

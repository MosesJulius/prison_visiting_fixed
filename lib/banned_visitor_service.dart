import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:prison_visiting_fixed/dashboard/banned_visitors_page.dart';

class BannedVisitorService {
  static const String _baseUrl =
      'http://localhost:8080/api/v1/bannedVisitor/getting';

  static Future<List<BannedVisitor>> getAllBannedVisitors() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse
          .map((visitor) => BannedVisitor.fromJson(visitor))
          .toList();
    } else {
      throw Exception('Failed to load banned visitors');
    }
  }

  // Add update and delete methods as needed, following the same pattern
}

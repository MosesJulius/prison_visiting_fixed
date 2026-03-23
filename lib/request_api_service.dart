// ignore_for_file: unused_import

import 'package:http/http.dart' as http;
import 'package:prison_visiting_fixed/visit_request_model.dart';
import 'dart:convert';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class VisitRequestApiService {
  static String get _baseUrl => '${ApiConfig.baseUrl}/request';

  static Future<bool> checkInmateExists(
    String inmateId,
    String inmateName,
  ) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/prisoner/prisoner/getting',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final inmates = data
            .map(
              (json) => {
                'inmateId': json['inmateId']?.toString() ?? '',
                'firstName': json['firstName'] ?? '',
                'lastName': json['lastName'] ?? '',
              },
            )
            .toList();

        // Check if inmate exists by ID or name
        final exists = inmates.any(
          (inmate) =>
              inmate['inmateId'] == inmateId ||
              '${inmate['firstName']} ${inmate['lastName']}'.toLowerCase() ==
                  inmateName.toLowerCase(),
        );

        return exists;
      } else {
        throw Exception('Failed to fetch inmate list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error checking inmate existence: $e');
    }
  }

  static Future<bool> submitVisitRequest(VisitRequest request) async {
    // First check if the inmate exists
    final inmateExists = await checkInmateExists(
      request.inmateId,
      request.inmateName,
    );

    if (!inmateExists) {
      throw Exception('Inmate not found. Please check the inmate ID and name.');
    }

    final response = await AuthService.authenticatedRequest(
      '$_baseUrl/adding',
      method: 'POST',
      body: request.toJson(),
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to submit visit request: ${response.body}');
    }
  }
}

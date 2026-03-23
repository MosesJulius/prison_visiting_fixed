// ignore_for_file: avoid_print, unused_import

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/constants.dart';

class NetworkTest {
  static List<String> get testUrls {
    if (kIsWeb) {
      // For web, prioritize localhost
      return [
        'http://localhost:8080/api/v1',
        'http://127.0.0.1:8080/api/v1',
        'http://192.168.66.253:8080/api/v1',
        'http://192.168.1.100:8080/api/v1',
        'http://192.168.0.100:8080/api/v1',
      ];
    } else {
      // For mobile, prioritize IP addresses
      return [
        'http://192.168.66.253:8080/api/v1',
        'http://10.0.2.2:8080/api/v1', // Android emulator
        'http://localhost:8080/api/v1',
        'http://127.0.0.1:8080/api/v1',
        'http://192.168.1.100:8080/api/v1',
        'http://192.168.0.100:8080/api/v1',
      ];
    }
  }

  static Future<Map<String, dynamic>> testBackendConnection() async {
    Map<String, dynamic> results = {};

    for (String url in testUrls) {
      try {
        print('🔍 Testing connection to: $url');

        // Test basic connectivity
        final response = await http
            .get(
              Uri.parse('$url/signing/signIn/validate'),
              headers: {'Content-Type': 'application/json'},
            )
            .timeout(const Duration(seconds: 5));

        results[url] = {
          'reachable': true,
          'statusCode': response.statusCode,
          'response': response.body,
        };

        print('✅ $url is reachable (Status: ${response.statusCode})');
      } catch (e) {
        results[url] = {'reachable': false, 'error': e.toString()};
        print('❌ $url is not reachable: $e');
      }
    }

    return results;
  }

  static Future<String?> findWorkingBackend() async {
    final results = await testBackendConnection();

    for (String url in testUrls) {
      if (results[url]?['reachable'] == true) {
        print('🎯 Found working backend: $url');
        return url;
      }
    }

    print('❌ No working backend found');
    return null;
  }

  static void printTestResults(Map<String, dynamic> results) {
    print('\n📊 Backend Connection Test Results:');
    print('=====================================');

    results.forEach((url, result) {
      if (result['reachable'] == true) {
        print('✅ $url');
        print('   Status: ${result['statusCode']}');
        print('   Response: ${result['response']}');
      } else {
        print('❌ $url');
        print('   Error: ${result['error']}');
      }
      print('');
    });
  }

  static Future<Map<String, dynamic>> testConnections() async {
    final List<String> urls = [
      ApiConfig.baseUrl,
      'http://localhost:8080/api/v1',
      'http://127.0.0.1:8080/api/v1',
      'http://10.0.2.2:8080/api/v1', // Android emulator
    ];

    final Map<String, dynamic> results = {};

    for (String url in urls) {
      try {
        final response = await http
            .get(Uri.parse('$url/signing/signIn/validate'))
            .timeout(const Duration(seconds: 5));

        results[url] = {
          'status': response.statusCode,
          'working': response.statusCode == 200,
          'error': null,
        };
      } catch (e) {
        results[url] = {
          'status': null,
          'working': false,
          'error': e.toString(),
        };
      }
    }

    return results;
  }
}

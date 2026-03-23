// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// API Configuration
class ApiConfig {
  // Use localhost for web, IP address for mobile
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api/v1';
    } else {
      return 'http://192.168.134.253:8080/api/v1';
    }
  }

  // Alternative URLs you can try for mobile:
  // static const String mobileBaseUrl = 'http://10.0.2.2:8080/api/v1'; // For Android emulator
  // static const String mobileBaseUrl = 'http://127.0.0.1:8080/api/v1';

  // Test the backend connection and return working URL
  static Future<String> getWorkingBaseUrl() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/signing/signIn/validate'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return baseUrl;
      }
    } catch (e) {
      print('Backend connection failed: $e');
    }

    // Fallback to alternative URLs
    if (kIsWeb) {
      return 'http://127.0.0.1:8080/api/v1';
    } else {
      return 'http://10.0.2.2:8080/api/v1';
    }
  }
}

// App Colors
const Color kPrimaryColor = Color(0xFF2196F3);
const Color kSecondaryColor = Color(0xFF1976D2);
const Color kAccentColor = Color(0xFF64B5F6);
const Color kBackgroundColor = Color(0xFFF5F5F5);
const Color kTextColor = Color(0xFF333333);
const Color kErrorColor = Color(0xFFD32F2F);
const Color kSuccessColor = Color(0xFF388E3C);
const Color kWarningColor = Color(0xFFFFA000);

// App Text Styles
const TextStyle kHeadingStyle = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.bold,
  color: kTextColor,
);

const TextStyle kSubheadingStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w600,
  color: kTextColor,
);

const TextStyle kBodyStyle = TextStyle(fontSize: 16, color: kTextColor);

// App Dimensions
const double kDefaultPadding = 16.0;
const double kDefaultMargin = 16.0;
const double kDefaultRadius = 8.0;

// App Routes
class AppRoutes {
  static const String home = '/home';
  static const String signin = '/signin';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot';
  static const String schedule = '/schedule';
  static const String requestVisit = '/request';
  static const String dashboard = '/dashboard';
}

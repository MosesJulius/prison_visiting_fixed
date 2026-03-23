// ignore_for_file: avoid_print, unnecessary_import, implementation_imports

import 'dart:convert';
import 'dart:convert' show base64Url;
import 'package:flutter/src/widgets/framework.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prison_visiting_fixed/constants.dart';

class AuthService {
  static final String baseUrl = ApiConfig.baseUrl;
  static const String tokenKey = 'jwt_token';
  static const String userRoleKey = 'user_role';
  static const String userEmailKey = 'user_email';

  // Sign in user and store JWT token
  static Future<Map<String, dynamic>> signIn(
    String email,
    String password,
  ) async {
    try {
      print('🔍 [AUTH DEBUG] Attempting to sign in with email: $email');
      print(
        '🔍 [AUTH DEBUG] Making request to: $baseUrl/signing/signIn/validate',
      );

      final response = await http.post(
        Uri.parse('$baseUrl/signing/signIn/validate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('🔍 [AUTH DEBUG] Response status code: ${response.statusCode}');
      print('🔍 [AUTH DEBUG] Response headers: ${response.headers}');
      print('🔍 [AUTH DEBUG] Response body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        print('🔍 [AUTH DEBUG] Authentication successful');
        // Store JWT token and user info
        await _storeToken(responseData['token']);
        await _storeUserInfo(
          responseData['role'],
          responseData['user']['email'],
        );

        return {
          'success': true,
          'role': responseData['role'],
          'message': responseData['message'],
        };
      } else {
        print(
          '🔍 [AUTH DEBUG] Authentication failed. Response data: $responseData',
        );
        return {
          'success': false,
          'message': responseData['message'] ?? 'Sign in failed',
        };
      }
    } catch (e) {
      print('🔍 [AUTH DEBUG] Exception during sign in: $e');
      print('🔍 [AUTH DEBUG] Exception type: ${e.runtimeType}');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Register new user
  static Future<Map<String, dynamic>> register(
    String fullName,
    String email,
    String password, {
    required String apiUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register/register/adding'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': fullName,
          'email': email,
          'password': password,
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Check if server is reachable
  static Future<bool> _isServerReachable() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/register/register/adding'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode <
          500; // Any response means server is reachable
    } catch (e) {
      return false;
    }
  }

  // Reset password by updating the register table
  static Future<Map<String, dynamic>> resetPassword(
    String email,
    String newPassword,
  ) async {
    try {
      print('🔍 [RESET DEBUG] Attempting to reset password for email: $email');

      // Check if server is reachable first
      bool isServerReachable = await _isServerReachable();
      if (!isServerReachable) {
        return {
          'success': false,
          'message':
              'Server is not reachable. Please check your internet connection and try again.',
        };
      }

      // Try multiple possible endpoints with different HTTP methods
      final List<Map<String, dynamic>> possibleRequests = [
        {'method': 'PUT', 'url': '$baseUrl/register/register/reset'},
        {'method': 'PUT', 'url': '$baseUrl/register/register/update'},
        {'method': 'PUT', 'url': '$baseUrl/register/register/password/reset'},
        {'method': 'PUT', 'url': '$baseUrl/register/register/update/$email'},
        {'method': 'POST', 'url': '$baseUrl/register/register/reset'},
        {'method': 'POST', 'url': '$baseUrl/register/register/update'},
        {'method': 'POST', 'url': '$baseUrl/register/register/password/reset'},
        // Try using the same endpoint as registration but with different body
        {'method': 'POST', 'url': '$baseUrl/register/register/adding'},
      ];

      for (Map<String, dynamic> request in possibleRequests) {
        String method = request['method'];
        String endpoint = request['url'];
        print('🔍 [RESET DEBUG] Trying $method request to: $endpoint');

        try {
          http.Response response;
          Map<String, dynamic> requestBody = {
            'email': email,
            'password': newPassword,
          };

          // For the registration endpoint, add a flag to indicate password reset
          if (endpoint.contains('/adding')) {
            requestBody['isPasswordReset'] = true;
          }

          if (method == 'PUT') {
            response = await http
                .put(
                  Uri.parse(endpoint),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode(requestBody),
                )
                .timeout(const Duration(seconds: 10));
          } else {
            response = await http
                .post(
                  Uri.parse(endpoint),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode(requestBody),
                )
                .timeout(const Duration(seconds: 10));
          }

          print(
            '🔍 [RESET DEBUG] Response status code: ${response.statusCode}',
          );
          print('🔍 [RESET DEBUG] Response body: ${response.body}');

          // Check if response body is empty
          if (response.body.isEmpty) {
            print(
              '🔍 [RESET DEBUG] Empty response body received for endpoint: $endpoint',
            );
            continue; // Try next endpoint
          }

          // Try to parse JSON response
          Map<String, dynamic> responseData;
          try {
            responseData = jsonDecode(response.body);
          } catch (jsonError) {
            print(
              '🔍 [RESET DEBUG] JSON parsing error for endpoint $endpoint: $jsonError',
            );
            continue; // Try next endpoint
          }

          if (response.statusCode == 200 && responseData['success'] == true) {
            print(
              '🔍 [RESET DEBUG] Password reset successful with endpoint: $endpoint',
            );
            return {
              'success': true,
              'message': responseData['message'] ?? 'Password reset successful',
            };
          } else if (response.statusCode == 200) {
            // Even if success is not true, if we get a 200 response, the endpoint exists
            print(
              '🔍 [RESET DEBUG] Endpoint exists but password reset failed: $endpoint',
            );
            return {
              'success': false,
              'message': responseData['message'] ?? 'Password reset failed',
            };
          }
        } catch (endpointError) {
          print(
            '🔍 [RESET DEBUG] Error with endpoint $endpoint: $endpointError',
          );
          continue; // Try next endpoint
        }
      }

      // If we get here, none of the endpoints worked
      print('🔍 [RESET DEBUG] All endpoints failed');
      return {
        'success': false,
        'message':
            'Unable to connect to password reset service. Please check your internet connection and try again.',
      };
    } catch (e) {
      print('🔍 [RESET DEBUG] Exception during password reset: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get stored JWT token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // Store JWT token
  static Future<void> _storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  // Store user info
  static Future<void> _storeUserInfo(String role, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userRoleKey, role);
    await prefs.setString(userEmailKey, email);
  }

  // Get user role
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userRoleKey);
  }

  // Get user email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userEmailKey);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Logout user
  static Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userRoleKey);
    await prefs.remove(userEmailKey);
  }

  // Make authenticated request
  static Future<http.Response> authenticatedRequest(
    String url, {
    String method = 'GET',
    Map<String, dynamic>? body,
  }) async {
    final token = await getToken();

    // Check if token exists
    if (token == null) {
      throw Exception('No JWT token found. Please login again.');
    }

    // Check if token is expired (basic check)
    if (_isTokenExpired(token)) {
      print('⚠️ [AUTH] JWT token appears to be expired');
      // You might want to trigger a token refresh here
    }

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    print('🔍 [AUTH DEBUG] Making authenticated request to: $url');
    print('🔍 [AUTH DEBUG] Token: ${token.substring(0, 20)}...');
    print('🔍 [AUTH DEBUG] Headers: $headers');

    switch (method.toUpperCase()) {
      case 'GET':
        return await http.get(Uri.parse(url), headers: headers);
      case 'POST':
        return await http.post(
          Uri.parse(url),
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
      case 'PUT':
        return await http.put(
          Uri.parse(url),
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
      case 'DELETE':
        return await http.delete(Uri.parse(url), headers: headers);
      default:
        throw Exception('Unsupported HTTP method: $method');
    }
  }

  // Check if JWT token is expired (basic validation)
  static bool _isTokenExpired(String token) {
    try {
      // JWT tokens have 3 parts separated by dots
      final parts = token.split('.');
      if (parts.length != 3) return true;

      // Decode the payload (second part)
      final payload = parts[1];
      // Add padding if needed for base64 decoding
      final normalizedPayload = base64Url.normalize(payload);
      final decodedPayload = utf8.decode(base64Url.decode(normalizedPayload));
      final payloadMap = jsonDecode(decodedPayload);

      // Check expiration time
      final exp = payloadMap['exp'];
      if (exp == null) return false; // No expiration set

      final expirationTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();

      print('🔍 [AUTH DEBUG] Token expires at: $expirationTime');
      print('🔍 [AUTH DEBUG] Current time: $now');
      print('🔍 [AUTH DEBUG] Token expired: ${now.isAfter(expirationTime)}');

      return now.isAfter(expirationTime);
    } catch (e) {
      print('⚠️ [AUTH] Error checking token expiration: $e');
      return false; // Assume valid if we can't check
    }
  }

  // Get user profile (example of protected endpoint)
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await authenticatedRequest('$baseUrl/signing/profile');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': 'Failed to get profile'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Reset password for forgot password functionality
  static Future<Map<String, dynamic>> resetPasswordForgot(
    String email,
    String newPassword,
  ) async {
    try {
      print('🔍 [AUTH DEBUG] Attempting to reset password for email: $email');
      print(
        '🔍 [AUTH DEBUG] Making request to: $baseUrl/signing/resetPassword',
      );

      final response = await http
          .post(
            Uri.parse('$baseUrl/signing/resetPassword'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'newPassword': newPassword}),
          )
          .timeout(const Duration(seconds: 10));

      print('🔍 [AUTH DEBUG] Response status code: ${response.statusCode}');
      print('🔍 [AUTH DEBUG] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          print('🔍 [AUTH DEBUG] Password reset successful');
          return {
            'success': true,
            'message': responseData['message'] ?? 'Password reset successful!',
          };
        } else {
          print(
            '🔍 [AUTH DEBUG] Password reset failed: ${responseData['message']}',
          );
          return {
            'success': false,
            'message': responseData['message'] ?? 'Password reset failed!',
          };
        }
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Email not found. Please check your email address.',
        };
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              responseData['message'] ??
              'Invalid request. Please check your input.',
        };
      } else {
        return {
          'success': false,
          'message': 'Server error. Please try again later.',
        };
      }
    } catch (e) {
      print('🔍 [AUTH DEBUG] Password reset error: $e');

      // Check if it's a network/timeout error
      if (e.toString().contains('TimeoutException') ||
          e.toString().contains('SocketException') ||
          e.toString().contains('HandshakeException')) {
        return {
          'success': false,
          'message':
              'Network error. Please check your internet connection and try again.',
        };
      }

      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }
}

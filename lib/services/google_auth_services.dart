import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:prison_visiting_fixed/constants.dart';

// Refactored to remove firebase_auth dependency for web compatibility
class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  static Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return {'success': false, 'message': 'Google sign-in was cancelled'};
      }

      // Send user data to your backend directly
      final result = await _sendToBackend(googleUser);
      return result;
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> _sendToBackend(
    GoogleSignInAccount user,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/signing/google-signin'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': user.email,
          'fullName': user.displayName ?? 'Google User',
          'googleId': user.id,
          'photoUrl': user.photoUrl,
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        return {
          'success': true,
          'role': responseData['role'] ?? 'USER',
          'message': responseData['message'] ?? 'Google sign-in successful',
          'token': responseData['token'],
          'user': responseData['user'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Google sign-in failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error communicating with server: $e',
      };
    }
  }

  static Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}

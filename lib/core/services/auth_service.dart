// lib/core/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:solar_radian/core/config/api_config.dart';
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/core/utils/error_handler.dart';
import 'package:solar_radian/core/services/network_service.dart';

class AuthService {
  UserModel? _currentUser;
  String? _token;
  final Logger _logger = Logger();
  final Connectivity _connectivity = Connectivity();

  // Get the stored token
  Future<String?> getToken() async {
    if (_token != null) return _token;

    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('user_token');
    return _token;
  }

  // Store token
  Future<void> _storeToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_token', token);
    _logger.d('Token stored successfully');
  }

  // Clear token
  Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_token');
    _logger.d('Token cleared');
  }

  // Real login method with API
  Future<UserModel?> login(String email, String password) async {
    try {
      // Check internet connection
      await NetworkService.checkConnection();

      _logger.i('Attempting login for: $email');

      // First get CSRF cookie
      await http.get(Uri.parse(ApiConfig.csrfUrl));

      // Then login
      final response = await http
          .post(
            Uri.parse(ApiConfig.login),
            headers: ApiConfig.baseHeaders,
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 30));

      _logger.d('Login response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['token'];

        // Store token
        await _storeToken(token);

        // Create user model
        _currentUser = UserModel.fromJson(data['user']);
        _logger.i('Login successful for user: ${_currentUser?.email}');
        return _currentUser;
      } else {
        final errorData = ErrorHandler.parseApiError(response.body);
        throw Exception(ErrorHandler.getAuthErrorMessage(errorData));
      }
    } catch (e) {
      _logger.e('Login error: $e');
      rethrow;
    }
  }

  // Google login (to be implemented later)
  Future<UserModel?> loginWithGoogle() async {
    _logger.w("Google login not implemented yet.");
    return null;
  }

  UserModel? get currentUser => _currentUser;

  Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: ApiConfig.headers(token: token),
        );
      }
    } catch (e) {
      _logger.e('Logout error: $e');
    } finally {
      _currentUser = null;
      await _clearToken();
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Get user data from stored token
  Future<UserModel?> getUserFromToken() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/user'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _currentUser = UserModel.fromJson(data);
        return _currentUser;
      }
    } catch (e) {
      _logger.e('Error getting user from token: $e');
    }

    return null;
  }

  // ----------------- Password Reset Methods -----------------

  static Future<Map<String, dynamic>> requestPasswordResetOtp(
    String email,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.forgotPassword),
        headers: ApiConfig.baseHeaders,
        body: json.encode({'email': email}),
      );

      final responseData = json.decode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': responseData['message'] ?? 'OTP sent successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send OTP. Please try again.',
      };
    }
  }

  static Future<Map<String, dynamic>> verifyOtp(
    String email,
    String otp,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/password/verify-otp'),
        headers: ApiConfig.baseHeaders,
        body: json.encode({'email': email, 'otp': otp}),
      );

      final responseData = json.decode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': responseData['message'],
        'reset_token': responseData['reset_token'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to verify OTP. Please try again.',
      };
    }
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.resetPassword),
        headers: ApiConfig.baseHeaders,
        body: json.encode({
          'email': email,
          'reset_token': resetToken,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      final responseData = json.decode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': responseData['message'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to reset password. Please try again.',
      };
    }
  }
}

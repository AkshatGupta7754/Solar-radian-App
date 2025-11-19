// lib/features/shared/providers/auth_provider.dart

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/data/local_storage.dart';
import 'package:solar_radian/core/services/api_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _authToken;
  String? _error;

  UserModel? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  UserRole get role =>
      _user?.role ?? UserRole.customer; // Changed from UserRole.user
  String? get authToken => _authToken;

  final _storage = LocalStorage();
  late final GoogleSignIn _googleSignIn;

  AuthProvider() {
    if (kIsWeb) {
      _googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        clientId:
            '635517408154-tamhlthehmm20ve304cv1n7jrobans50.apps.googleusercontent.com',
      );
    } else {
      _googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        serverClientId:
            '635517408154-tamhlthehmm20ve304cv1n7jrobans50.apps.googleusercontent.com',
      );
    }
  }

  // Regular login
  Future<bool> loginWithApi(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post('/login', {
        'email': email,
        'password': password,
      });

      print('Login response: $response');

      if (response is Map<String, dynamic>) {
        if (response.containsKey('error')) {
          _isLoading = false;
          _error = response['error'];
          notifyListeners();
          return false;
        }

        if (response.containsKey('token') && response.containsKey('user')) {
          final token = response['token'] as String;
          final userData = response['user'] as Map<String, dynamic>;

          _user = UserModel.fromJson(userData);
          _authToken = token;
          _isLoggedIn = true;

          await _storage.saveToken(token);
          await _storage.saveUserRole(roleToString(_user!.role));

          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = "Missing token or user data in response";
        }
      } else {
        _error = "Invalid response type";
      }
    } catch (e) {
      _error = 'Login error: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Google Sign-In
  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      GoogleSignInAccount? googleAccount;

      if (kIsWeb) {
        try {
          googleAccount = await _googleSignIn.signInSilently();
          if (googleAccount == null) {
            googleAccount = await _googleSignIn.signIn();
          }
        } catch (e) {
          print('Web Google sign-in error: $e');
          googleAccount = await _googleSignIn.signIn();
        }
      } else {
        googleAccount = await _googleSignIn.signIn();
      }

      if (googleAccount == null) {
        _isLoading = false;
        _error = 'Google sign-in cancelled';
        notifyListeners();
        return false;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleAccount.authentication;

      final Map<String, dynamic> requestData = {
        'access_token': googleAuth.accessToken,
      };

      if (googleAuth.idToken != null) {
        requestData['id_token'] = googleAuth.idToken;
      }

      requestData['platform'] = kIsWeb ? 'web' : 'mobile';

      print(
        'Sending to backend: ${{'has_access_token': googleAuth.accessToken != null, 'has_id_token': googleAuth.idToken != null, 'platform': kIsWeb ? 'web' : 'mobile'}}',
      );

      final response = await ApiService.post(
        '/auth/google/callback',
        requestData,
      );

      print('Google login response: $response');

      if (response is Map<String, dynamic>) {
        if (response.containsKey('error')) {
          _isLoading = false;
          _error = response['error'];
          notifyListeners();
          return false;
        }

        if (response.containsKey('token') && response.containsKey('user')) {
          final token = response['token'] as String;
          final userData = response['user'] as Map<String, dynamic>;

          _user = UserModel.fromJson(userData);
          _authToken = token;
          _isLoggedIn = true;

          await _storage.saveToken(token);
          await _storage.saveUserRole(roleToString(_user!.role));

          print('Google login successful! User role: ${_user!.role}');

          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = "Missing token or user data in response: ${response.keys}";
        }
      } else {
        _error = "Invalid response type: ${response.runtimeType}";
      }
    } catch (e) {
      _error = 'Google login error: $e';
      print('Google login error details: $e');

      if (kIsWeb) {
        _error =
            'Google sign-in failed on web. Please try again or use email login.';
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();

      if (_authToken != null) {
        try {
          await ApiService.post('/logout', {});
        } catch (e) {
          print('Logout API error: $e');
        }
      }
    } catch (e) {
      print('Google sign-out error: $e');
    } finally {
      _user = null;
      _authToken = null;
      _isLoggedIn = false;
      await _storage.clearAll();
      notifyListeners();
    }
  }

  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _storage.getToken();
      final roleString = await _storage.getUserRole();

      if (token != null && roleString != null) {
        _authToken = token;
        _isLoggedIn = true;

        _user = UserModel(
          id: 'stored_user_id',
          customId: 'stored_custom_id',
          name: 'User',
          email: 'user@example.com',
          role: roleFromString(roleString),
        );
      } else {
        _isLoggedIn = false;
        _user = null;
        _authToken = null;
      }
    } catch (e) {
      print('Error checking login status: $e');
      _isLoggedIn = false;
      _user = null;
      _authToken = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  UserRole roleFromString(String roleString) {
    switch (roleString.toLowerCase()) {
      case 'super_admin':
        return UserRole.super_admin;
      case 'admin':
        return UserRole.admin;
      case 'employee':
        return UserRole.employee;
      case 'user': // Handle 'user' as 'customer' for backward compatibility
      case 'customer':
        return UserRole.customer;
      default:
        return UserRole.customer;
    }
  }

  String roleToString(UserRole role) {
    switch (role) {
      case UserRole.super_admin:
        return 'super_admin';
      case UserRole.admin:
        return 'admin';
      case UserRole.employee:
        return 'employee';
      case UserRole.customer:
        return 'customer';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

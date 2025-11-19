// lib/core/config/constants.dart
import 'package:flutter/material.dart';

/// App-wide constants
class AppConstants {
  static const String appName = 'Solar Radian';
  static const Duration splashDelay = Duration(seconds: 2);
}

/// Role names (can be used for display purposes)
class RoleLabels {
  static const Map<String, String> names = {
    'super_admin': 'Super Administrator',
    'admin': 'Administrator',
    'employee': 'Employee',
    'user': 'User',
  };
}

/// Common color palette
class AppColors {
  static const primary = Colors.teal;
  static const secondary = Colors.orange;
  static const danger = Colors.redAccent;
  static const success = Colors.green;
  static const warning = Colors.amber;
}

/// API or SharedPreferences keys
class StorageKeys {
  static const String userToken = 'user_token';
  static const String userRole = 'user_role';
  static const String userId = 'user_id';
  static const String userName = 'user_name';
  static const String userEmail = 'user_email';
}

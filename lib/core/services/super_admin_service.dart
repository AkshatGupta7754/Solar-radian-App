import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/core/config/api_config.dart';

class SuperAdminService {
  // Get all staff users
  static Future<List<UserModel>> getStaffUsers(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/super/staff-users'),
      headers: ApiConfig.headers(token: token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((userData) => UserModel.fromJson(userData)).toList();
    } else {
      throw Exception('Failed to load users: ${response.statusCode}');
    }
  }

  // Register new admin/employee
  static Future<bool> registerUser({
    required String token,
    required String name,
    required String email,
    required String role,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/super/register'),
      headers: ApiConfig.headers(token: token),
      body: json.encode({
        'name': name,
        'email': email,
        'role': role,
        'password': password,
        'password_confirmation': password,
      }),
    );

    return response.statusCode == 201;
  }

  // Reset user password (POST, matches backend)
  static Future<bool> resetPassword({
    required String token,
    required String userId,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/super/reset-password/$userId');

    // 🔍 Debug request
    debugPrint("📡 POST -> $url");
    debugPrint("Headers: ${ApiConfig.headers(token: token)}");
    debugPrint(
      "Body: {password: $newPassword, password_confirmation: $confirmPassword}",
    );

    final response = await http.post(
      url,
      headers: ApiConfig.headers(token: token),
      body: json.encode({
        'password': newPassword,
        'password_confirmation': confirmPassword,
      }),
    );

    // 🔍 Debug response
    debugPrint("⬅️ Response ${response.statusCode}: ${response.body}");

    return response.statusCode == 200;
  }

  // Delete user
  static Future<bool> deleteUser({
    required String token,
    required String userId,
  }) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/super/delete-user/$userId'),
      headers: ApiConfig.headers(token: token),
    );

    return response.statusCode == 200;
  }
}

// lib/core/services/attendance_service.dart
import 'dart:typed_data';
import 'package:solar_radian/core/config/api_config.dart';
import 'package:solar_radian/core/services/api_service.dart';
import 'package:solar_radian/core/models/attendance_model.dart';
import 'package:solar_radian/core/models/attendance_summary_model.dart';

class AttendanceService {
  Future<Map<String, dynamic>> markAttendance({
    required String token,
    required String placeName,
    required DateTime markedAt,
    required Uint8List photoBytes,
    required String photoName,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final formData = {
        'place_name': placeName,
        'marked_at': markedAt.toIso8601String(),
        if (latitude != null) 'latitude': latitude.toString(),
        if (longitude != null) 'longitude': longitude.toString(),
      };

      // FIXED: Use markAttendance endpoint (for employees to submit)
      final response = await ApiService.postMultipart(
        ApiConfig.markAttendance, // CHANGED FROM: ApiConfig.attendance
        formData,
        photoBytes,
        photoName,
        token: token,
      );

      return Map<String, dynamic>.from(response);
    } catch (e) {
      print('Error in markAttendance: $e');
      rethrow;
    }
  }

  /// Get all attendance records as AttendanceModel objects
  Future<List<AttendanceModel>> getAllAttendance({
    required String token,
    required bool isAdmin, // ADD THIS PARAMETER
  }) async {
    try {
      // FIXED: Use different endpoints based on user role
      final String endpoint = isAdmin
          ? ApiConfig
                .allAttendance // For admin: /api/admin/attendance
          : ApiConfig
                .myAttendance; // For employee: /api/attendance/my-attendance

      final data = await ApiService.get(
        endpoint, // CHANGED FROM: ApiConfig.attendance
        headers: {'Authorization': 'Bearer $token'},
      );

      // Handle different response formats
      if (data is List) {
        return data
            .map<AttendanceModel>(
              (item) => AttendanceModel.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      if (data is Map && data['data'] is List) {
        return (data['data'] as List)
            .map<AttendanceModel>(
              (item) => AttendanceModel.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      return [];
    } catch (e) {
      print('Error fetching attendance: $e');
      rethrow;
    }
  }

  /// Get attendance statistics
  Future<Map<String, int>> getAttendanceStats({required String token}) async {
    try {
      // FIXED: Use admin endpoint for stats
      final data = await ApiService.get(
        ApiConfig.attendanceStats, // CHANGED: Use dedicated stats endpoint
        headers: {'Authorization': 'Bearer $token'},
      );

      // Handle the response format from your stats endpoint
      if (data is Map && data['data'] is Map) {
        return Map<String, int>.from(data['data'] as Map);
      }

      return {'total': 0, 'approved': 0, 'pending': 0, 'rejected': 0};
    } catch (e) {
      print('Error getting stats: $e');
      return {'total': 0, 'approved': 0, 'pending': 0, 'rejected': 0};
    }
  }

  /// Approve attendance - ADMIN ONLY
  Future<bool> approveAttendance(int id, String token) async {
    try {
      final response = await ApiService.put(
        ApiConfig.approveAttendance(id),
        {'status': 'approved'},
        headers: {'Authorization': 'Bearer $token'},
      );

      return (response is Map) && (response['status'] == true);
    } catch (e) {
      print('Error approving attendance: $e');
      rethrow;
    }
  }

  /// Reject attendance - ADMIN ONLY
  Future<bool> rejectAttendance(int id, String token) async {
    try {
      final response = await ApiService.put(
        ApiConfig.rejectAttendance(id),
        {'status': 'rejected'},
        headers: {'Authorization': 'Bearer $token'},
      );

      return (response is Map) && (response['status'] == true);
    } catch (e) {
      print('Error rejecting attendance: $e');
      rethrow;
    }
  }

  /// Get employee attendance summary - ADMIN ONLY
  Future<List<AttendanceSummary>> getEmployeeAttendanceSummary({
    required String token,
    int? month,
    int? year,
  }) async {
    try {
      // Build URL with query parameters
      String url = ApiConfig.employeeAttendanceSummary;
      if (month != null || year != null) {
        final params = <String>[];
        if (month != null) params.add('month=$month');
        if (year != null) params.add('year=$year');
        url += '?${params.join('&')}';
      }

      final response = await ApiService.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response is Map &&
          response['status'] == true &&
          response['data'] is List) {
        return (response['data'] as List)
            .map<AttendanceSummary>(
              (item) =>
                  AttendanceSummary.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception('Failed to fetch employee attendance summary');
    } catch (e) {
      print('Error fetching employee attendance summary: $e');
      rethrow;
    }
  }

  // Backward compatibility method - ADD isAdmin PARAMETER
  Future<List<Map<String, dynamic>>> getAllAttendanceAsMap({
    required String token,
    required bool isAdmin,
  }) async {
    final models = await getAllAttendance(token: token, isAdmin: isAdmin);
    return models.map((model) => model.toJson()).toList();
  }
}

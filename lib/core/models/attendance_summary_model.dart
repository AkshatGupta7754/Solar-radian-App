// lib/core/models/attendance_summary_model.dart
import 'package:flutter/material.dart';

class AttendanceSummary {
  final String employeeId;
  final String employeeName;
  final String employeeEmail;
  final int totalAttendance;
  final int approvedAttendance;
  final int pendingAttendance;
  final int rejectedAttendance;
  final double attendanceRate;
  final DateTime? lastAttendanceDate;
  final String? lastAttendanceStatus;

  AttendanceSummary({
    required this.employeeId,
    required this.employeeName,
    required this.employeeEmail,
    required this.totalAttendance,
    required this.approvedAttendance,
    required this.pendingAttendance,
    required this.rejectedAttendance,
    required this.attendanceRate,
    this.lastAttendanceDate,
    this.lastAttendanceStatus,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      employeeId: json['employee_id'].toString(),
      employeeName: json['employee_name'] ?? 'Unknown',
      employeeEmail: json['employee_email'] ?? '',
      totalAttendance: json['total_attendance'] ?? 0,
      approvedAttendance: json['approved_attendance'] ?? 0,
      pendingAttendance: json['pending_attendance'] ?? 0,
      rejectedAttendance: json['rejected_attendance'] ?? 0,
      attendanceRate: double.parse(json['attendance_rate']?.toString() ?? '0'),
      lastAttendanceDate: json['last_attendance_date'] != null
          ? DateTime.parse(json['last_attendance_date'])
          : null,
      lastAttendanceStatus: json['last_attendance_status'],
    );
  }

  // FIXED: Changed return type from Colors to Color
  Color get statusColor {
    if (attendanceRate >= 90) return Colors.green;
    if (attendanceRate >= 70) return Colors.orange;
    return Colors.red;
  }

  String get formattedRate => '${attendanceRate.toStringAsFixed(1)}%';

  String get lastActivity {
    if (lastAttendanceDate == null) return 'No attendance';
    final now = DateTime.now();
    final difference = now.difference(lastAttendanceDate!);

    if (difference.inDays > 0) return '${difference.inDays}d ago';
    if (difference.inHours > 0) return '${difference.inHours}h ago';
    return '${difference.inMinutes}m ago';
  }
}

// lib/core/models/attendance_model.dart
import 'package:flutter/material.dart';

class AttendanceModel {
  final int? id;
  final int? employeeId;
  final String? employeeName;
  final String? placeName;
  final double? latitude;
  final double? longitude;
  final DateTime? markedAt;
  final String? status;
  final String? imageUrl;
  final DateTime? createdAt;

  AttendanceModel({
    this.id,
    this.employeeId,
    this.employeeName,
    this.placeName,
    this.latitude,
    this.longitude,
    this.markedAt,
    this.status,
    this.imageUrl,
    this.createdAt,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    DateTime? _parse(String? s) {
      if (s == null) return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        return null;
      }
    }

    return AttendanceModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      employeeId: json['employee_id'] is int
          ? json['employee_id']
          : int.tryParse('${json['employee_id']}'),
      employeeName:
          json['employee_name'] ?? json['user_name'] ?? json['user']?['name'],
      placeName: json['place_name'] ?? json['place'],
      latitude: json['latitude'] != null
          ? double.tryParse('${json['latitude']}')
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse('${json['longitude']}')
          : null,
      markedAt: _parse(json['marked_at'] ?? json['markedAt']),
      status: json['status']?.toString(),
      imageUrl: json['image_url'] ?? json['image_path'] ?? json['image'],
      createdAt: _parse(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'employee_id': employeeId,
    'employee_name': employeeName,
    'place_name': placeName,
    'latitude': latitude,
    'longitude': longitude,
    'marked_at': markedAt?.toIso8601String(),
    'status': status,
    'image_url': imageUrl,
    'created_at': createdAt?.toIso8601String(),
  };

  // NEW: Helper method to format place name
  String get formattedPlaceName {
    if (placeName == null || placeName!.isEmpty) {
      return 'Unknown Location';
    }

    // If it's a coordinate format, make it more readable
    if (placeName!.contains('Lat:') && placeName!.contains('Lng:')) {
      final latMatch = RegExp(r'Lat: ([\d\.]+)').firstMatch(placeName!);
      final lngMatch = RegExp(r'Lng: ([\d\.]+)').firstMatch(placeName!);

      if (latMatch != null && lngMatch != null) {
        final lat = double.tryParse(latMatch.group(1)!);
        final lng = double.tryParse(lngMatch.group(1)!);

        if (lat != null && lng != null) {
          return 'Coordinates: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
        }
      }
      return placeName!;
    }

    return placeName!;
  }

  // Helper methods for UI
  String get statusFormatted {
    switch (status?.toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'pending':
        return 'Pending Review';
      default:
        return status ?? 'Unknown';
    }
  }

  Color get statusColor {
    switch (status?.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String get formattedDate {
    if (markedAt == null) return 'Unknown date';
    return '${markedAt!.day}/${markedAt!.month}/${markedAt!.year}';
  }

  String get formattedTime {
    if (markedAt == null) return 'Unknown time';
    return '${markedAt!.hour}:${markedAt!.minute.toString().padLeft(2, '0')}';
  }

  bool get canApproveReject => status?.toLowerCase() == 'pending';
}

// lib/core/services/project_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/project_model.dart';

class ProjectService {
  final String baseUrl;

  ProjectService({this.baseUrl = 'https://app.solarradian.com/api'});

  Future<List<ProjectModel>> getEmployeeProjects(String token) async {
    return _fetchProjects(ApiConfig.employeeProjects, token);
  }

  Future<List<ProjectModel>> getAdminProjects(String token) async {
    return _fetchProjects(ApiConfig.adminProjects, token);
  }

  Future<List<ProjectModel>> getCustomerProjects(String token) async {
    return _fetchProjects(ApiConfig.customerProjects, token);
  }

  /// 🔹 Generic fetch projects
  Future<List<ProjectModel>> _fetchProjects(String url, String token) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is Map && data.containsKey('projects')) {
          return List<ProjectModel>.from(
            data['projects'].map((x) => ProjectModel.fromJson(x)),
          );
        } else if (data is List) {
          return List<ProjectModel>.from(
            data.map((x) => ProjectModel.fromJson(x)),
          );
        } else {
          throw Exception('Invalid response format from server');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to load projects: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 🔹 Unified Project Detail Fetcher
  Future<ProjectModel> getProjectDetail(
    int projectId,
    String role,
    String token,
  ) async {
    try {
      String url;
      switch (role.toLowerCase()) {
        case 'admin':
          url = ApiConfig.adminProjectDetail(projectId);
          break;
        case 'employee':
          url = ApiConfig.employeeProjectDetail(projectId);
          break;
        case 'customer':
          url = ApiConfig.customerProjectDetail(projectId);
          break;
        default:
          throw Exception('Unknown user role: $role');
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['project'] is Map<String, dynamic>) {
          return ProjectModel.fromJson(data['project']);
        } else {
          throw Exception(
            'Invalid response format: project field is not a map',
          );
        }
      } else {
        throw Exception(
          'Failed to load project details: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProjectStage(
    int projectId,
    int stageId,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      final url = ApiConfig.updateProjectStage(projectId, stageId);

      final response = await http.put(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'message': responseData['message'] ?? 'Stage updated successfully',
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to update stage: ${response.statusCode}',
          'error': response.body,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getProjectReports(String token) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.projectReports),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load reports: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  // ================= CUSTOM ID METHODS =================

  /// 🔹 Create a new project using CUSTOM IDs
  Future<Map<String, dynamic>> createProject(
    String token, {
    required String name,
    required String description,
    required String employeeCustomId,
    required String customerCustomId,
    required double totalValue,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/admin/projects'),
        headers: ApiConfig.headers(token: token),
        body: json.encode({
          'name': name,
          'description': description,
          'employee_custom_id': employeeCustomId,
          'customer_custom_id': customerCustomId,
          'total_value': totalValue,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create project: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 🔹 Assign existing project using CUSTOM IDs
  Future<Map<String, dynamic>> assignProjectToEmployee(
    String projectCustomId,
    String employeeCustomId,
    String customerCustomId,
    String token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/admin/projects/assign'),
        headers: ApiConfig.headers(token: token),
        body: json.encode({
          'project_custom_id': projectCustomId,
          'employee_custom_id': employeeCustomId,
          'customer_custom_id': customerCustomId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to assign project: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 🔹 Helper to load projects based on role
  Future<List<ProjectModel>> getProjectsByRole(
    String role,
    String token,
  ) async {
    switch (role.toLowerCase()) {
      case 'admin':
        return await getAdminProjects(token);
      case 'employee':
        return await getEmployeeProjects(token);
      case 'customer':
        return await getCustomerProjects(token);
      default:
        throw Exception('Unknown user role: $role');
    }
  }

  /// 🔹 Get project updates
  Future<List<ProjectUpdateModel>> getProjectUpdates(
    int projectId,
    String token,
  ) async {
    try {
      final url = ApiConfig.projectUpdates(projectId);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['updates'] is List) {
          return List<ProjectUpdateModel>.from(
            data['updates'].map((x) => ProjectUpdateModel.fromJson(x)),
          );
        } else {
          return [];
        }
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  /// 🔹 NEW: Get notifications for customer
  Future<List<Map<String, dynamic>>> getNotifications(String token) async {
    try {
      final projects = await getCustomerProjects(token);
      final List<Map<String, dynamic>> notifications = [];

      for (final project in projects) {
        final updates = await getProjectUpdates(project.id, token);
        for (final update in updates) {
          notifications.add({
            'id': update.id,
            'title': 'Project Update',
            'message': update.updateText,
            'project_id': project.id,
            'project_name': project.name,
            'timestamp': update.createdAt,
            'read': false,
          });
        }
      }

      return notifications;
    } catch (e) {
      return [];
    }
  }

  /// 🔹 Get assignment resources (customers and employees with custom IDs)
  Future<Map<String, dynamic>> getAssignmentResources(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/admin/assignment-resources'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load resources: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 🔹 Get customer-employee assignments with custom IDs
  Future<List<dynamic>> getCustomerEmployeeAssignments(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/admin/customer-employee-assignments'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load assignments: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}

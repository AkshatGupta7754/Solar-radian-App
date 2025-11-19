//lib/features/shared/providers/admin_provider.dart
import 'package:flutter/material.dart';
import 'package:solar_radian/core/services/project_service.dart';

class AdminProvider with ChangeNotifier {
  List<dynamic> _customers = [];
  List<dynamic> _employees = [];
  List<dynamic> _projects = []; // ← Added projects list
  List<dynamic> _assignments = [];
  bool _isLoading = false;

  List<dynamic> get customers => _customers;
  List<dynamic> get employees => _employees;
  List<dynamic> get projects => _projects; // ← Added getter
  List<dynamic> get assignments => _assignments;
  bool get isLoading => _isLoading;

  Future<void> loadAssignmentResources(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ProjectService().getAssignmentResources(token);
      _customers = response['customers'] ?? [];
      _employees = response['employees'] ?? [];
      _projects = response['projects'] ?? []; // ← Added projects
    } catch (e) {
      print('Error loading resources: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAssignments(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _assignments = await ProjectService().getCustomerEmployeeAssignments(
        token,
      );
    } catch (e) {
      print('Error loading assignments: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // NEW: Create project with custom IDs
  Future<bool> createProject({
    required String token,
    required String name,
    required String description,
    required String employeeCustomId,
    required String customerCustomId,
    required double totalValue,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ProjectService().createProject(
        token,
        name: name,
        description: description,
        employeeCustomId: employeeCustomId,
        customerCustomId: customerCustomId,
        totalValue: totalValue,
      );
      return true;
    } catch (e) {
      print('Error creating project: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // NEW: Assign project with custom IDs
  Future<bool> assignProject({
    required String token,
    required String projectCustomId,
    required String employeeCustomId,
    required String customerCustomId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ProjectService().assignProjectToEmployee(
        projectCustomId,
        employeeCustomId,
        customerCustomId,
        token,
      );
      return true;
    } catch (e) {
      print('Error assigning project: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _customers = [];
    _employees = [];
    _projects = []; // ← Clear projects too
    _assignments = [];
    notifyListeners();
  }
}

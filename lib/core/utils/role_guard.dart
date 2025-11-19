//lib/core/utils/role_guard.dart
import 'package:flutter/material.dart';
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/features/admin/screens/dashboard_screen.dart';
import 'package:solar_radian/features/employee/screens/dashboard_screen.dart';
import 'package:solar_radian/features/user/screens/dashboard_screen.dart';
import 'package:solar_radian/features/super_admin/screens/dashboard_screen.dart';

class RoleGuard {
  static Widget handleRoute({
    required UserRole role,
    required Widget adminScreen,
    required Widget employeeScreen,
    required Widget userScreen,
    required Widget superAdminScreen,
  }) {
    switch (role) {
      case UserRole.super_admin:
        return superAdminScreen;
      case UserRole.admin:
        return adminScreen;
      case UserRole.employee:
        return employeeScreen;
      case UserRole.customer: // Changed from UserRole.user
        return userScreen;
    }
  }

  // Helper method to get dashboard based on role
  static Widget getDashboardByRole(UserRole role) {
    return handleRoute(
      role: role,
      adminScreen: const AdminDashboardScreen(),
      employeeScreen: const EmployeeDashboardScreen(),
      userScreen: const UserDashboardScreen(),
      superAdminScreen: const SuperAdminDashboardScreen(),
    );
  }

  // Helper method to check if user has access to specific roles
  static bool hasAccess(UserRole userRole, List<UserRole> allowedRoles) {
    return allowedRoles.contains(userRole);
  }

  // Helper method to get role name as string
  static String getRoleName(UserRole role) {
    switch (role) {
      case UserRole.super_admin:
        return 'Super Admin';
      case UserRole.admin:
        return 'Admin';
      case UserRole.employee:
        return 'Employee';
      case UserRole.customer:
        return 'Customer';
    }
  }
}

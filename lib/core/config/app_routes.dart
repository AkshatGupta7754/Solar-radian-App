//lib/core/config/app_routes.dart
import 'package:flutter/material.dart';
import 'package:solar_radian/core/models/project_model.dart';

// Auth screens
import 'package:solar_radian/features/auth/screens/login_screen.dart';
import 'package:solar_radian/features/auth/screens/splash_screen.dart';
import 'package:solar_radian/features/auth/screens/forgot_password_screen.dart';
import 'package:solar_radian/features/auth/screens/verify_otp_screen.dart';
import 'package:solar_radian/features/auth/screens/reset_password_screen.dart';

// User screens
import 'package:solar_radian/features/user/screens/dashboard_screen.dart';
import 'package:solar_radian/features/user/screens/project_progress_screen.dart';
import 'package:solar_radian/features/user/screens/about_screen.dart';
import 'package:solar_radian/features/user/screens/rooftop_solar_screen.dart';
import 'package:solar_radian/features/user/screens/pm_surya_ghar_screen.dart';
import 'package:solar_radian/features/user/screens/delhi_policy_screen.dart';
import 'package:solar_radian/features/user/screens/blog_screen.dart';
import 'package:solar_radian/features/user/screens/partner_screen.dart';
import 'package:solar_radian/features/user/screens/contact_screen.dart';
import 'package:solar_radian/features/user/screens/solar_finance_screen.dart';

// Employee screens
import 'package:solar_radian/features/employee/screens/dashboard_screen.dart'
    as employee;
import 'package:solar_radian/features/employee/screens/task_list_screen.dart';
import 'package:solar_radian/features/employee/screens/attendance_screen.dart';
import 'package:solar_radian/features/employee/screens/employee_projects_screen.dart';
import 'package:solar_radian/features/employee/screens/employee_project_detail.dart';

// Admin screens
import 'package:solar_radian/features/admin/screens/dashboard_screen.dart'
    as admin;
import 'package:solar_radian/features/admin/screens/manage_tasks_screen.dart';
import 'package:solar_radian/features/admin/screens/manage_attendance_screen.dart';
import 'package:solar_radian/features/admin/screens/manage_leaves_screen.dart';
import 'package:solar_radian/features/admin/screens/assign_project_screen.dart';
import 'package:solar_radian/features/admin/screens/project_assignment_screen.dart';
import 'package:solar_radian/features/admin/screens/project_list_screen.dart';
import 'package:solar_radian/features/admin/screens/project_report_screen.dart';
import 'package:solar_radian/features/admin/screens/customer_list_screen.dart';
import 'package:solar_radian/features/admin/screens/employee_list_screen.dart';

// super_admin screens
import 'package:solar_radian/features/super_admin/screens/dashboard_screen.dart';
import 'package:solar_radian/features/super_admin/screens/staff_management_screen.dart';

class AppRoutes {
  // Common
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp'; // Add this route
  static const String resetPassword = '/reset-password'; // Keep this route

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String manageTasks = '/admin/tasks';
  static const String manageAttendance = '/admin/attendance';
  static const String manageLeaves = '/admin/leaves';
  static const String assignProject = '/admin/assign-project';
  static const String adminProjectList = '/admin/projects';
  static const String adminProjectAssignment = '/admin/project-assignment';
  static const String adminProjectReports = '/admin/project-reports';
  static const String adminCustomers = '/admin/customers';
  static const String adminEmployees = '/admin/employees';

  // Employee
  static const String employeeDashboard = '/employee/dashboard';
  static const String taskList = '/employee/tasks';
  static const String attendance = '/employee/attendance';
  static const String employeeProjects = '/employee/projects';
  static const String employeeProjectDetail = '/employee/project-detail';

  // User
  static const String userDashboard = '/user/dashboard';
  static const String projectProgress = '/user/project-progress';
  static const String about = '/user/about';
  static const String rooftopSolar = '/user/rooftop';
  static const String pmSuryaGhar = '/user/pm-surya';
  static const String delhiPolicy = '/user/delhi-policy';
  static const String blog = '/user/blog';
  static const String partner = '/user/partner';
  static const String contact = '/user/contact';
  static const String solarFinance = '/user/solar-finance';

  //super_admin
  static const String superAdminDashboard = '/super-admin/dashboard';
  static const String staffManagement = '/super-admin/staff-management';

  static Map<String, WidgetBuilder> get routes => {
    // Auth
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    // Note: verifyOtp and resetPassword are handled in onGenerateRoute
    // because they require arguments

    // Admin
    adminDashboard: (context) => const admin.AdminDashboardScreen(),
    manageTasks: (context) => const ManageTasksScreen(),
    manageAttendance: (context) => const ManageAttendanceScreen(),
    manageLeaves: (context) => const ManageLeavesScreen(),
    assignProject: (context) => AssignProjectScreen(),
    adminProjectList: (context) => const ProjectListScreen(),
    adminProjectAssignment: (context) => const ProjectAssignmentScreen(),
    adminProjectReports: (context) => const ProjectReportsScreen(),
    adminCustomers: (context) => const CustomerListScreen(),
    adminEmployees: (context) => const EmployeeListScreen(),

    // Employee
    employeeDashboard: (context) => const employee.EmployeeDashboardScreen(),
    taskList: (context) => const TaskListScreen(),
    attendance: (context) => const AttendanceScreen(),
    employeeProjects: (context) =>
        const EmployeeProjectsScreen(), // Fixed class name
    employeeProjectDetail: (context) {
      final project =
          ModalRoute.of(context)!.settings.arguments as ProjectModel;
      return EmployeeProjectDetail(project: project); // Fixed class name
    },

    // User
    userDashboard: (context) => const UserDashboardScreen(),
    projectProgress: (context) => const ProjectProgressScreen(),
    about: (context) => const AboutScreen(),
    rooftopSolar: (context) => const RooftopSolarScreen(),
    pmSuryaGhar: (context) => const PMSuryaGharScreen(),
    delhiPolicy: (context) => const DelhiPolicyScreen(),
    blog: (context) => BlogScreen(),
    partner: (context) => const PartnerScreen(),
    contact: (context) => const ContactScreen(),
    solarFinance: (context) => const SolarFinanceScreen(),

    // super_admin
    superAdminDashboard: (context) => const SuperAdminDashboardScreen(),
    staffManagement: (context) => const StaffManagementScreen(),
  };
}

library api_config;

class ApiConfig {
  static const String baseUrl = "https://app.solarradian.com/api";

  static const String csrfUrl =
      "https://app.solarradian.com/sanctum/csrf-cookie";

  // Auth endpoints
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';

  // Password reset endpoints
  static const String forgotPassword = '$baseUrl/password/otp-request';
  static const String resetPassword = '$baseUrl/password/reset';
  static const String validateResetToken = '$baseUrl/validate-reset-token';

  // Add OTP verification endpoint
  static const String verifyOtp = '$baseUrl/password/verify-otp';

  // Project endpoints
  static const String employeeProjects = '$baseUrl/projects/my-projects';
  static const String adminProjects = '$baseUrl/admin/projects/all';
  static const String customerProjects = '$baseUrl/projects';

  static String employeeProjectDetail(int id) => '$baseUrl/projects/$id';
  static String adminProjectDetail(int id) => '$baseUrl/projects/$id';
  static String customerProjectDetail(int id) => '$baseUrl/projects/$id';

  static String updateProjectStage(int projectId, int stageId) =>
      '$baseUrl/projects/$projectId/stages/$stageId';

  static const String projectReports = '$baseUrl/admin/projects/reports';
  static const String assignProject = '$baseUrl/projects/assign';
  static const String createProject = '$baseUrl/projects';

  static const String adminAssignmentResources =
      '$baseUrl/admin/assignment-resources';
  static const String adminCustomerEmployeeAssignments =
      '$baseUrl/admin/customer-employee-assignments';
  static const String adminCreateProject = '$baseUrl/admin/projects';
  static const String adminAssignProject = '$baseUrl/admin/projects/assign';

  // Project updates endpoints
  static String projectUpdates(int projectId) =>
      '$baseUrl/projects/$projectId/updates';

  // ===== ATTENDANCE ENDPOINTS =====
  static const String markAttendance = '$baseUrl/attendance';
  static const String myAttendance = '$baseUrl/attendance/my-attendance';
  static const String allAttendance = '$baseUrl/admin/attendance';
  static const String employeeAttendanceSummary =
      '$baseUrl/admin/attendance-summary';
  static const String attendanceStats = '$baseUrl/admin/attendance-stats';

  static String approveAttendance(int id) =>
      '$baseUrl/admin/attendance/$id/approve';
  static String rejectAttendance(int id) =>
      '$baseUrl/admin/attendance/$id/reject';

  // ===== QUOTATION ENDPOINTS - ADDED =====
  static const String generateQuotation = '$baseUrl/quotations/generate';
  static const String myQuotations = '$baseUrl/quotations/my-quotations';
  static const String allQuotations = '$baseUrl/quotations';
  static String deleteQuotation(String id) => '$baseUrl/quotations/$id';
  static String getQuotation(String id) => '$baseUrl/quotations/$id';

  // ===== SUPER ADMIN ENDPOINTS =====
  static const String superAdminStaffUsers = '$baseUrl/super/staff-users';
  static const String superAdminRegister = '$baseUrl/super/register';
  static String superAdminResetPassword(String userId) =>
      '$baseUrl/super/reset-password/$userId';
  static String superAdminDeleteUser(String userId) =>
      '$baseUrl/super/delete-user/$userId';

  // Headers getter
  static Map<String, String> get baseHeaders {
    return {'Content-Type': 'application/json', 'Accept': 'application/json'};
  }

  // Headers with token
  static Map<String, String> headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Multipart headers for file uploads
  static Map<String, String> multipartHeaders({String? token}) {
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }
}

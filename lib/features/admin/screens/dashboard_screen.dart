// lib/features/admin/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:solar_radian/core/services/attendance_service.dart';
import 'package:solar_radian/features/admin/widgets/navigation_drawer.dart';
import '../widgets/employee_count_card.dart';
import '../widgets/task_summary_card.dart';
import '../widgets/attendance_overview_card.dart';
import '../widgets/leave_requests_card.dart';
import '../widgets/reports_export_card.dart';
import '../widgets/broadcast_notification_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_radian/core/config/constants.dart';
import 'employee_attendance_summary_screen.dart';

// ✅ CORRECT IMPORT PATHS
import 'project_list_screen.dart';
import 'assign_project_screen.dart';
import 'project_assignment_screen.dart'; // NEW: For assigning existing projects
import 'project_report_screen.dart';
import '../../employee/screens/quotation_list_screen.dart';

// ✅ NEW IMPORTS
import 'customer_list_screen.dart';
import 'employee_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AttendanceService _attendanceService = AttendanceService();

  bool _isLoading = true;
  String? _error;

  int total = 0;
  int approved = 0;
  int pending = 0;
  int rejected = 0;

  @override
  void initState() {
    super.initState();
    _fetchAttendanceSummary();
  }

  Future<void> _fetchAttendanceSummary() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(StorageKeys.userToken) ?? '';

      if (token.isEmpty) {
        setState(() {
          _error = "User token not found.";
          _isLoading = false;
        });
        return;
      }

      final attendanceList = await _attendanceService.getAllAttendance(
        token: token,
        isAdmin: true,
      );

      int t = attendanceList.length;
      int app = 0, pen = 0, rej = 0;

      for (final att in attendanceList) {
        final status = (att.status ?? '').toString().toLowerCase();
        if (status == 'approved') {
          app++;
        } else if (status == 'pending') {
          pen++;
        } else if (status == 'rejected') {
          rej++;
        }
      }

      setState(() {
        total = t;
        approved = app;
        pending = pen;
        rejected = rej;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load attendance data: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.teal,
        ),
      ),
    );
  }

  Widget _buildProjectCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: iconColor ?? Colors.teal),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      drawer: const AdminNavigationDrawer(),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(child: Text(_error!))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Overview"),
                    const EmployeeCountCard(),
                    const SizedBox(height: 16),

                    // ✅ NEW: User Management Section
                    _buildSectionTitle("User Management"),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.9,
                      children: [
                        _buildProjectCard(
                          title: "All Customers",
                          icon: Icons.people,
                          iconColor: Colors.blue,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CustomerListScreen(),
                              ),
                            );
                          },
                        ),
                        _buildProjectCard(
                          title: "All Employees",
                          icon: Icons.engineering,
                          iconColor: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EmployeeListScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildSectionTitle("Attendance & Leaves"),
                    AttendanceOverviewCard(
                      total: total,
                      approved: approved,
                      pending: pending,
                      rejected: rejected,
                    ),
                    const SizedBox(height: 16),

                    // Employee Attendance Summary Card
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.people, color: Colors.purple),
                        title: const Text('Employee Attendance Summary'),
                        subtitle: const Text(
                          'View detailed attendance by employee',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const EmployeeAttendanceSummaryScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildSectionTitle("Reports"),
                    const ReportsExportCard(),
                    const SizedBox(height: 16),

                    _buildSectionTitle("Communications"),
                    const BroadcastNotificationCard(),
                    const SizedBox(height: 16),

                    // QUOTATION SECTION
                    _buildSectionTitle("Quotations"),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.list_alt,
                          color: Colors.purple,
                        ),
                        title: const Text('All Quotations'),
                        subtitle: const Text('Manage all employee quotations'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  QuotationListScreen(isAdmin: true),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ✅ UPDATED: Enhanced Projects Section
                    _buildSectionTitle("Project Management"),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.9,
                      children: [
                        _buildProjectCard(
                          title: "All Projects",
                          icon: Icons.folder_open,
                          iconColor: Colors.blue,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProjectListScreen(),
                            ),
                          ),
                        ),
                        _buildProjectCard(
                          title: "Create Project",
                          icon: Icons.add_circle,
                          iconColor: Colors.green,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AssignProjectScreen(),
                            ),
                          ),
                        ),
                        _buildProjectCard(
                          title: "Assign Project",
                          icon: Icons.assignment_ind,
                          iconColor: Colors.orange,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProjectAssignmentScreen(),
                            ),
                          ),
                        ),
                        _buildProjectCard(
                          title: "Project Reports",
                          icon: Icons.bar_chart,
                          iconColor: Colors.purple,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProjectReportsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStatItem(String title, IconData icon, String value) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.teal),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

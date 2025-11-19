// lib/features/employee/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_radian/core/config/constants.dart';
import 'package:solar_radian/core/services/attendance_service.dart';
import 'package:solar_radian/core/services/project_service.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/features/employee/widgets/attendance_overview_card.dart';
import 'package:solar_radian/features/employee/widgets/attendance_card.dart';
// Use the QuotationListScreen import
import 'package:solar_radian/features/employee/screens/quotation_list_screen.dart';

class EmployeeDashboardScreen extends StatefulWidget {
  const EmployeeDashboardScreen({Key? key}) : super(key: key);

  @override
  _EmployeeDashboardScreenState createState() =>
      _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  final ProjectService _projectService = ProjectService();
  String? _token;
  String? _employeeName;
  String? _employeeEmail;

  int total = 0, approved = 0, pending = 0, rejected = 0;
  List<ProjectModel> projects = [];
  bool isLoadingProjects = false;

  @override
  void initState() {
    super.initState();
    _loadTokenAndFetch();
    _loadEmployeeInfo();
  }

  Future<void> _loadEmployeeInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _employeeName = prefs.getString(StorageKeys.userName) ?? 'Employee';
    });
  }

  Future<void> _loadTokenAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(StorageKeys.userToken);

    if (_token != null && _token!.isNotEmpty) {
      await _fetchAttendanceSummary();
      await _fetchProjects();
    }
  }

  Future<void> _fetchAttendanceSummary() async {
    try {
      final rows = await _attendanceService.getAllAttendance(
        token: _token!,
        isAdmin: false,
      );

      if (rows.isNotEmpty) {
        print('First employee attendance item: ${rows.first.toJson()}');
      }

      setState(() {
        total = rows.length;
        approved = rows
            .where((a) => (a.status ?? '').toLowerCase() == 'approved')
            .length;
        pending = rows
            .where((a) => (a.status ?? '').toLowerCase() == 'pending')
            .length;
        rejected = rows
            .where((a) => (a.status ?? '').toLowerCase() == 'rejected')
            .length;
      });
    } catch (e) {
      debugPrint('Employee summary fetch error: $e');
    }
  }

  Future<void> _fetchProjects() async {
    if (_token == null) return;

    setState(() {
      isLoadingProjects = true;
    });

    try {
      final projectsList = await _projectService.getEmployeeProjects(_token!);
      setState(() {
        projects = projectsList;
        isLoadingProjects = false;
      });
    } catch (e) {
      setState(() {
        isLoadingProjects = false;
      });
      debugPrint('Error fetching projects: $e');
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget _buildProjectCard(ProjectModel project) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Text(
            '${project.progress}%',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(project.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progress: ${project.progress}%',
              style: const TextStyle(fontSize: 12),
            ),
            if (project.currentStage != null)
              Text(
                'Current Stage: ${project.currentStage!.name}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward),
        onTap: () {
          Navigator.pushNamed(
            context,
            '/employee/project-detail',
            arguments: project,
          );
        },
      ),
    );
  }

  Widget _buildProjectsSection() {
    if (isLoadingProjects) {
      return const Center(child: CircularProgressIndicator());
    }

    if (projects.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No projects assigned',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Projects',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...projects.take(3).map(_buildProjectCard).toList(),
        if (projects.length > 3)
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/employee/projects');
            },
            child: const Text('View All Projects'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTokenAndFetch,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(_employeeName ?? "Employee"),
              accountEmail: Text(_employeeEmail ?? "Solar Radian Employee"),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.blue),
              ),
              decoration: const BoxDecoration(color: Colors.blue),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.work),
              title: const Text('My Projects'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/employee/projects');
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Mark Attendance'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/employee/attendance');
              },
            ),
            // Add Quotations option to drawer
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Quotations'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const QuotationListScreen(isAdmin: false),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      // Add floating action button for creating quotations
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to quotation list screen which should have its own FAB for creation
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const QuotationListScreen(isAdmin: false),
            ),
          );
        },
        backgroundColor: Colors.purple,
        child: const Icon(Icons.list_alt, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: _loadTokenAndFetch,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              // Attendance Overview
              AttendanceOverviewCard(
                total: total,
                approved: approved,
                pending: pending,
                rejected: rejected,
              ),
              const SizedBox(height: 16),

              // Quick Attendance Action
              const AttendanceCard(),
              const SizedBox(height: 16),

              // Mark Attendance Button
              ElevatedButton.icon(
                icon: const Icon(Icons.access_time),
                label: const Text('Mark Attendance'),
                onPressed: () {
                  Navigator.pushNamed(context, '/employee/attendance');
                },
              ),
              const SizedBox(height: 24),

              // Projects Section
              _buildProjectsSection(),
              const SizedBox(height: 16),

              // Quick Actions (removed tasks and settings)
              const Text(
                'Quick Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2,
                ),
                children: [
                  _buildQuickAction(
                    icon: Icons.work,
                    label: 'Projects',
                    onTap: () =>
                        Navigator.pushNamed(context, '/employee/projects'),
                  ),
                  _buildQuickAction(
                    icon: Icons.access_time,
                    label: 'Attendance',
                    onTap: () =>
                        Navigator.pushNamed(context, '/employee/attendance'),
                  ),
                  // Add Quotations to quick actions
                  _buildQuickAction(
                    icon: Icons.list_alt,
                    label: 'Quotations',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const QuotationListScreen(isAdmin: false),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

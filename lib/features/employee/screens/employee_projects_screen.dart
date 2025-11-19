// lib/features/user/screens/project_progress_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/core/services/project_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/employee/screens/employee_project_detail.dart';

class EmployeeProjectsScreen extends StatefulWidget {
  const EmployeeProjectsScreen({super.key});

  @override
  _EmployeeProjectsScreenState createState() => _EmployeeProjectsScreenState();
}

class _EmployeeProjectsScreenState extends State<EmployeeProjectsScreen> {
  List<ProjectModel> projects = [];
  bool isLoading = true;
  String? errorMessage;

  // Add network error detection helper
  bool _isNetworkError(dynamic error) {
    final errorString = error.toString();
    return errorString.contains('SocketException') ||
        errorString.contains('Failed host lookup') ||
        errorString.contains('app.solarradian.com') ||
        errorString.contains('no address associated with hostname') ||
        errorString.contains('errno=7') ||
        errorString.contains('Connection failed') ||
        errorString.contains('Network is unreachable');
  }

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final token = context.read<AuthProvider>().authToken!;
      final projectsList = await ProjectService().getEmployeeProjects(token);

      setState(() {
        projects = projectsList;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        if (_isNetworkError(e)) {
          errorMessage =
              'You are currently offline. Please check your internet connection and try again.';
        } else {
          errorMessage = 'Failed to load projects: $e';
        }
      });
    }
  }

  Widget _buildProjectCard(ProjectModel project) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(project.name),
        subtitle: Text('Progress: ${project.progress}%'),
        trailing: const Icon(Icons.arrow_forward),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmployeeProjectDetail(project: project),
            ),
          );
        },
      ),
    );
  }

  // Add friendly error widget
  Widget _buildErrorWidget() {
    final isOffline = errorMessage != null && _isNetworkError(errorMessage!);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isOffline ? Icons.wifi_off : Icons.error,
              size: 64,
              color: isOffline ? Colors.orange : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              isOffline ? 'No Internet Connection' : 'Error Loading Projects',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadProjects,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadProjects),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? _buildErrorWidget() // Use the new error widget
          : projects.isEmpty
          ? const Center(child: Text('No projects assigned'))
          : RefreshIndicator(
              onRefresh: _loadProjects,
              child: ListView.builder(
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  return _buildProjectCard(projects[index]);
                },
              ),
            ),
    );
  }
}

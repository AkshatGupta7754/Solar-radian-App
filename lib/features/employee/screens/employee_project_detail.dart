// lib/features/employee/screens/employee_project_detail.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/core/services/project_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/shared/widgets/project_progress_view.dart';

class EmployeeProjectDetail extends StatefulWidget {
  final ProjectModel project;

  const EmployeeProjectDetail({super.key, required this.project});

  @override
  _EmployeeProjectDetailState createState() => _EmployeeProjectDetailState();
}

class _EmployeeProjectDetailState extends State<EmployeeProjectDetail> {
  late ProjectModel project;
  bool _isLoading = false;
  List<ProjectUpdateModel> updates = [];

  // Add network error detection helper
  bool _isNetworkError(dynamic error) {
    final errorString = error.toString();
    return errorString.contains('SocketException') ||
        errorString.contains('Failed host lookup') ||
        errorString.contains('app.solarradian.com') ||
        errorString.contains('no address associated with hostname') ||
        errorString.contains('errno=7');
  }

  @override
  void initState() {
    super.initState();
    project = widget.project;
    _loadUpdates();
  }

  Future<void> _loadUpdates() async {
    try {
      final token = context.read<AuthProvider>().authToken;
      if (token == null) return;

      final projectUpdates = await ProjectService().getProjectUpdates(
        project.id,
        token,
      );
      setState(() => updates = projectUpdates);
    } catch (e) {
      // Silently fail for updates - no UI change needed
    }
  }

  Future<void> _refreshProject() async {
    setState(() => _isLoading = true);
    try {
      final token = context.read<AuthProvider>().authToken;
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final updatedProject = await ProjectService().getProjectDetail(
        project.id,
        'employee',
        token,
      );
      setState(() => project = updatedProject);
      await _loadUpdates();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project refreshed successfully')),
      );
    } catch (e) {
      if (_isNetworkError(e)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No internet connection. Please check your network.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error refreshing project: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProject,
          ),
          // Notification badge
          if (updates.isNotEmpty)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () {
                    // Show updates dialog
                    _showUpdatesDialog();
                  },
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 14,
                      minHeight: 14,
                    ),
                    child: Text(
                      updates.length.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 8),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshProject,
              child: ProjectProgressView(project: project),
            ),
    );
  }

  void _showUpdatesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Project Updates'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: updates.length,
            itemBuilder: (context, index) {
              final update = updates[index];
              return ListTile(
                title: Text(update.updateText),
                subtitle: Text(
                  '${update.createdAt.day}/${update.createdAt.month}/${update.createdAt.year}',
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// lib/features/user/screens/project_progress_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/core/services/project_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class ProjectProgressScreen extends StatefulWidget {
  const ProjectProgressScreen({super.key});

  @override
  _ProjectProgressScreenState createState() => _ProjectProgressScreenState();
}

class _ProjectProgressScreenState extends State<ProjectProgressScreen> {
  List<ProjectModel> projects = [];
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProjects();
      _loadNotifications();
    });
  }

  Future<void> _loadProjects() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final token = authProvider.authToken;

      if (token == null || token.isEmpty) {
        setState(() {
          isLoading = false;
          errorMessage = 'Not authenticated. Please login again.';
        });
        return;
      }

      final projectsList = await ProjectService().getCustomerProjects(token);

      setState(() {
        projects = projectsList;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load projects. Please try again.';
      });
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final token = authProvider.authToken;

      if (token == null || token.isEmpty) return;

      final projectService = ProjectService();
      final notificationsList = await projectService.getNotifications(token);

      setState(() {
        notifications = notificationsList;
      });
    } catch (e) {
      // Silently fail for notifications
    }
  }

  Widget _buildProjectCard(ProjectModel project) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(project.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(project.description),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: project.progress / 100,
              backgroundColor: Colors.grey[300],
              color: Colors.green,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${project.progress}% Complete'),
                if (project.estimatedCompletion != null)
                  Text(
                    'Est. completion: ${DateFormat.yMd().format(project.estimatedCompletion!)}',
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Current Stage: ${project.currentStage?.name ?? 'Updated'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildPaymentSummary(project),
            const SizedBox(height: 8),
            _buildProjectUpdates(project),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummary(ProjectModel project) {
    final totalReceived =
        project.advancePayment + project.mainPayment + project.finalPayment;
    final balance = project.totalValue - totalReceived;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Summary:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text('Total Project Value: ₹${project.totalValue.toStringAsFixed(2)}'),
        Text(
          'Advance Payment (15%): ₹${project.advancePayment.toStringAsFixed(2)}',
        ),
        Text('Main Payment (80%): ₹${project.mainPayment.toStringAsFixed(2)}'),
        Text('Final Payment (5%): ₹${project.finalPayment.toStringAsFixed(2)}'),
        const Divider(),
        Text(
          'Total Paid: ₹${totalReceived.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          'Balance: ₹${balance.toStringAsFixed(2)}',
          style: TextStyle(
            color: balance > 0 ? Colors.red : Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildProjectUpdates(ProjectModel project) {
    final projectNotifications = notifications
        .where((n) => n['project_id'] == project.id)
        .toList();

    if (projectNotifications.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Updates:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        ...projectNotifications
            .take(3)
            .map(
              (notification) => ListTile(
                leading: const Icon(Icons.notifications, size: 16),
                title: Text(
                  notification['message'],
                  style: const TextStyle(fontSize: 12),
                ),
                subtitle: Text(
                  DateFormat.yMd().add_jm().format(notification['timestamp']),
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProjects,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No projects found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'You don\'t have any projects yet.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
        actions: [
          if (notifications.isNotEmpty)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () {
                    _showNotificationsDialog();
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
                      notifications.length.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 8),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadProjects();
              _loadNotifications();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? _buildErrorState()
          : projects.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: () async {
                await _loadProjects();
                await _loadNotifications();
              },
              child: ListView.builder(
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  final project = projects[index];
                  return _buildProjectCard(project);
                },
              ),
            ),
    );
  }

  void _showNotificationsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('All Notifications'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(notification['message']),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Project: ${notification['project_name']}'),
                    Text(
                      DateFormat.yMd().add_jm().format(
                        notification['timestamp'],
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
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

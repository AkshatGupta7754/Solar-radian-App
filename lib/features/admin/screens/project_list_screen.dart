//lib/features/admin/screens/project_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/core/services/project_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/admin/screens/project_detail_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  List<ProjectModel> projects = [];
  bool isLoading = true;
  bool _isOnline = true;
  String _errorMessage = '';
  final Connectivity _connectivity = Connectivity();

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _loadProjects();
  }

  Future<void> _checkConnectivity() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      setState(() {
        _isOnline = connectivityResult != ConnectivityResult.none;
      });
    } catch (e) {
      setState(() {
        _isOnline = false;
      });
    }
  }

  Future<void> _loadProjects() async {
    try {
      setState(() {
        isLoading = true;
        _errorMessage = '';
      });

      await _checkConnectivity();

      if (!_isOnline) {
        setState(() {
          _errorMessage =
              'Please connect to an active internet connection to view projects';
          isLoading = false;
        });
        return;
      }

      final auth = context.read<AuthProvider>();
      final token = auth.authToken;

      if (token == null || token.isEmpty) {
        setState(() {
          _errorMessage = 'Authentication required. Please log in again';
          isLoading = false;
        });
        return;
      }

      final service = ProjectService();
      final data = await service.getAdminProjects(token);
      setState(() {
        projects = data;
        isLoading = false;
        _errorMessage = '';
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        _errorMessage = _getFriendlyErrorMessage(e);
      });
    }
  }

  String _getFriendlyErrorMessage(dynamic error) {
    final errorString = error.toString();

    // Handle connectivity issues
    if (errorString.contains('SocketException') ||
        errorString.contains('Network is unreachable') ||
        errorString.contains('Failed host lookup') ||
        errorString.contains('Connection refused')) {
      return 'Please connect to an active internet connection to view projects';
    }

    // Handle authentication issues
    if (errorString.contains('401') ||
        errorString.contains('unauthorized') ||
        errorString.contains('No auth token')) {
      return 'Authentication failed. Please log in again';
    }

    // Handle server errors
    if (errorString.contains('500') || errorString.contains('server error')) {
      return 'Server is temporarily unavailable. Please try again later';
    }

    // Handle timeout errors
    if (errorString.contains('Timeout') || errorString.contains('timed out')) {
      return 'Request timed out. Please check your connection and try again';
    }

    // Generic error message for other cases
    return 'Failed to load projects. Please try again';
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isOnline ? Icons.error_outline : Icons.wifi_off,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No projects found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Projects will appear here once they are created and assigned',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/admin/assign-project');
              },
              child: const Text('Create First Project'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectList() {
    return ListView.builder(
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text(project.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("ID: ${project.customId}"),
                Text("Progress: ${project.progress}%"),
                if (project.customerCustomId != null)
                  Text("Customer: ${project.customerCustomId}"),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProjectDetailScreen(project: project),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Projects (Admin)"),
        actions: [
          // Connectivity indicator
          Icon(
            _isOnline ? Icons.wifi : Icons.wifi_off,
            color: _isOnline ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProjects,
            tooltip: 'Refresh projects',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? _buildErrorState()
          : projects.isEmpty
          ? _buildEmptyState()
          : _buildProjectList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (!_isOnline) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Please connect to the internet to create new projects',
                ),
              ),
            );
            return;
          }
          Navigator.pushNamed(context, '/admin/assign-project');
        },
        child: const Icon(Icons.add),
        tooltip: 'Create New Project',
      ),
    );
  }
}

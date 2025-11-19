//lib/features/admin/screens/project_report_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/core/services/project_service.dart';

class ProjectReportsScreen extends StatefulWidget {
  const ProjectReportsScreen({super.key});

  @override
  State<ProjectReportsScreen> createState() => _ProjectReportsScreenState();
}

class _ProjectReportsScreenState extends State<ProjectReportsScreen> {
  Map<String, dynamic> reportData = {};
  bool isLoading = true;
  bool _isOnline = true;
  String _errorMessage = '';
  final Connectivity _connectivity = Connectivity();

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _loadReports();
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

  Future<void> _loadReports() async {
    try {
      setState(() {
        isLoading = true;
        _errorMessage = '';
      });

      await _checkConnectivity();

      if (!_isOnline) {
        setState(() {
          _errorMessage =
              'Please connect to the internet to view project reports';
          isLoading = false;
        });
        return;
      }

      final token = context.read<AuthProvider>().authToken;
      if (token == null) {
        setState(() {
          _errorMessage = 'Authentication required. Please log in again';
          isLoading = false;
        });
        return;
      }

      final service = ProjectService();
      final data = await service.getProjectReports(token);

      setState(() {
        reportData = data;
        isLoading = false;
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
        errorString.contains('Failed host lookup')) {
      return 'Please check your internet connection and try again';
    }

    // Handle API key or authentication issues
    if (errorString.contains('401') || errorString.contains('unauthorized')) {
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

    // Handle no data errors
    if (errorString.contains('No reports found') ||
        errorString.contains('empty') ||
        errorString.contains('null')) {
      return 'No report data available';
    }

    // Generic error message for other cases
    return 'Failed to load project reports. Please try again';
  }

  Widget _buildReportCard(String title, dynamic value) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value.toString(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildEmployeePerformanceTable(List<dynamic> employees) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Employee Performance',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ...employees
                .map(
                  (employee) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(employee['employee_name'] ?? 'Unknown'),
                        ),
                        Expanded(
                          child: Text('Total: ${employee['total_projects']}'),
                        ),
                        Expanded(
                          child: Text('Active: ${employee['active_projects']}'),
                        ),
                        Expanded(
                          child: Text(
                            'Completed: ${employee['completed_projects']}',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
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
              onPressed: _loadReports,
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
            Icon(Icons.analytics_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No report data available',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Project reports will appear here once projects are created',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadReports,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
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
        title: const Text("Project Reports"),
        actions: [
          // Connectivity indicator
          Icon(
            _isOnline ? Icons.wifi : Icons.wifi_off,
            color: _isOnline ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
            tooltip: 'Refresh reports',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? _buildErrorState()
          : reportData.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overall Project Statistics
                  const Text(
                    'Overall Project Statistics',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  const SizedBox(height: 16),

                  _buildReportCard(
                    'Total Projects',
                    reportData['total_projects'] ?? 0,
                  ),
                  _buildReportCard(
                    'Active Projects',
                    reportData['active_projects'] ?? 0,
                  ),
                  _buildReportCard(
                    'Completed Projects',
                    reportData['completed_projects'] ?? 0,
                  ),

                  const SizedBox(height: 24),

                  // Employee Performance
                  if (reportData['employees_performance'] != null &&
                      (reportData['employees_performance'] as List).isNotEmpty)
                    _buildEmployeePerformanceTable(
                      List<dynamic>.from(reportData['employees_performance']),
                    ),

                  if (reportData['employees_performance'] == null ||
                      (reportData['employees_performance'] as List).isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No employee performance data available'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
